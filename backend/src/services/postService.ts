import mongoose, { ClientSession } from 'mongoose';
import Post, { IPost } from '../models/Post';
import User from '../models/User';
import Vote from '../models/Vote';
import PollVote from '../models/PollVote';
import { AppError } from '../utils/appError';
import { v4 as uuidv4 } from 'uuid';
import { notificationService } from './notificationService';

export class PostService {
  /**
   * Yardımcı: Veritabanı işlemleri için Transaction Yöneticisi
   * Bu fonksiyon sayesinde her metodun içinde try-catch-abort yazmak zorunda kalmayız.
   */
  private async withTransaction<T>(work: (session: ClientSession) => Promise<T>): Promise<T> {
    const session = await mongoose.startSession();
    session.startTransaction();
    try {
      const result = await work(session);
      await session.commitTransaction();
      return result;
    } catch (error) {
      await session.abortTransaction();
      throw error;
    } finally {
      session.endSession();
    }
  }

  /**
   * GÖNDERİ OLUŞTURMA (Post, Reply, Quote)
   */
  async createPost(userId: string, data: any, files: Express.Multer.File[]) {
    return this.withTransaction(async (session) => {
      // 1. Dosya ve Anketleri İşle
      const processedAttachments = this.processAttachments(data, files);

      // 2. İçerik Kontrolü
      if ((!data.text || data.text.trim().length === 0) && processedAttachments.length === 0) {
        throw new AppError('Post must contain text or attachments.', 400);
      }

      // 3. Postu Hazırla
      const newPost = new Post({
        author: userId,
        text: data.text,
        attachments: processedAttachments,
        visibility: data.visibility || 'public',
        replyPolicy: data.replyPolicy || 'everyone',
        location: data.location ? JSON.parse(data.location) : undefined,
        replyTo: data.replyTo || null,
        rootPost: data.rootPost || null,
        repostOf: data.repostOf || null
      });

      await newPost.save({ session });

      // 4. İstatistikleri Güncelle (User)
      const updateQuery: any = { 'stats.postsCount': 1 };
      processedAttachments.forEach(att => {
        if (att.type === 'Image') updateQuery['stats.photosCount'] = (updateQuery['stats.photosCount'] || 0) + 1;
        if (att.type === 'Video') updateQuery['stats.videosCount'] = (updateQuery['stats.videosCount'] || 0) + 1;
      });

      await User.findByIdAndUpdate(userId, { $inc: updateQuery }).session(session);

      // --- BİLDİRİM ENTEGRASYONU BAŞLANGICI ---

      // A. YORUM / CEVAP BİLDİRİMİ
      if (data.replyTo) {
        await this.updateReplyStats(data.replyTo, data.rootPost, session);

        // Üst postu bulup sahibine bildirim atalım
        // Not: await kullanmıyoruz (Fire-and-forget), ancak session içinde değil normal akışta çalışmalı.
        // Veriyi transaction içinde çektiğimizden emin olalım.
        const parentPost = await Post.findById(data.replyTo).select('author').session(session);
        if (parentPost) {
          // Root post ise 'comment', başka bir yoruma cevap ise 'reply'
          const notifType = data.rootPost && data.rootPost.toString() !== data.replyTo.toString()
            ? 'reply'
            : 'comment';

          notificationService.sendNotification(
            parentPost.author.toString(),
            userId,
            notifType,
            newPost._id.toString(), // İlgili kaynak yeni oluşturulan yorumdur
            data.text // Yorumun içeriğini bildirimde gösterebiliriz
          );
        }
      }

      // B. REPOST/QUOTE BİLDİRİMİ (Alıntılı Repost)
      if (data.repostOf) {
        await Post.findByIdAndUpdate(data.repostOf, {
          $inc: { 'stats.repostsCount': 1, 'stats.quotesCount': 1 }
        }).session(session);

        const originalPost = await Post.findById(data.repostOf).select('author').session(session);
        if (originalPost) {
          notificationService.sendNotification(
            originalPost.author.toString(),
            userId,
            'repost', // Quote aslında bir repost türüdür
            newPost._id.toString()
          );
        }
      }

      // C. MENTION (@ETİKET) BİLDİRİMİ
      if (data.text && data.text.includes('@')) {
        this.handleMentions(data.text, userId, newPost._id.toString());
      }

      // --- BİLDİRİM ENTEGRASYONU BİTİŞİ ---
      await newPost.populate('author', 'username firstName lastName profileImage isVerified isPremium');
      return newPost;
    });
  }

  /**
   * REPOST İŞLEMİ (Toggle: Varsa sil, yoksa ekle)
   */
  async toggleRepost(userId: string, postId: string) {
    return this.withTransaction(async (session) => {
      // Sadece "saf" repostları (text yok) bul
      const existingRepost = await Post.findOne({
        author: userId,
        repostOf: postId,
        text: { $exists: false }
      }).session(session);

      if (existingRepost) {
        // Geri al (Undo Repost)
        await Post.findByIdAndDelete(existingRepost._id).session(session);
        await Post.findByIdAndUpdate(postId, { $inc: { 'stats.repostsCount': -1 } }).session(session);
        return { isReposted: false };
      } else {
        // Oluştur (Do Repost)
        const newPost = new Post({ author: userId, repostOf: postId, visibility: 'public' });
        await newPost.save({ session });
        await Post.findByIdAndUpdate(postId, { $inc: { 'stats.repostsCount': 1 } }).session(session);
        return { isReposted: true };
      }
    });
  }

  /**
   * OYLAMA (Like / Dislike)
   */
  async toggleVote(userId: string, postId: string, type: 'like' | 'dislike') {
    return this.withTransaction(async (session) => {
      const existingVote = await Vote.findOne({ user: userId, post: postId }).session(session);
      let myVoteStatus: string | null = null;

      if (existingVote) {
        if (existingVote.type === type) {
          // Aynı oya tıklandı -> Kaldır
          await Vote.findByIdAndDelete(existingVote._id).session(session);
          await Post.findByIdAndUpdate(postId, { $inc: { [`stats.${type}sCount`]: -1 } }).session(session);
          myVoteStatus = null;
        } else {
          // Farklı oya tıklandı -> Değiştir
          const oldType = existingVote.type;
          existingVote.type = type;
          await existingVote.save({ session });
          await Post.findByIdAndUpdate(postId, {
            $inc: { [`stats.${oldType}sCount`]: -1, [`stats.${type}sCount`]: 1 }
          }).session(session);
          myVoteStatus = type;
        }
      } else {
        // Yeni oy
        await Vote.create([{ user: userId, post: postId, type }], { session });
        await Post.findByIdAndUpdate(postId, { $inc: { [`stats.${type}sCount`]: 1 } }).session(session);
        myVoteStatus = type;
      }



      const updatedPost = await Post.findById(postId).select('stats').session(session);

      if (myVoteStatus === 'like') {
        const post = await Post.findById(postId).select('author').session(session);
        if (post) {
          notificationService.sendNotification(
            post.author.toString(),
            userId,
            'like',
            postId
          );
        }
      }
      return { stats: updatedPost?.stats, myVote: myVoteStatus };
    });
  }

  /**
     * ANKET OYLAMA
     */
  async votePoll(userId: string, postId: string, optionId: string) {
    return this.withTransaction(async (session) => {
      // 1. ADIM: Önce Post'u çekip süresi dolmuş mu kontrol edelim (YENİ EKLENEN KISIM)
      const post = await Post.findById(postId).session(session);
      if (!post) throw new AppError('Post not found', 404);

      // Post içindeki anket attachment'ını bul
      const pollAttachment = post.attachments?.find((att: any) => att.type === 'Poll');
      if (!pollAttachment) throw new AppError('No poll found on this post', 400);

      // Süre kontrolü: Eğer bitiş tarihi varsa ve şu anki zaman bitişi geçtiyse hata fırlat
      if (pollAttachment.pollEndsAt && new Date() > new Date(pollAttachment.pollEndsAt)) {
        throw new AppError('This poll has ended. You cannot vote anymore.', 400);
      }

      // 2. ADIM: Mükerrer oy kontrolü (Mevcut Kod)
      const existingVote = await PollVote.findOne({ post: postId, user: userId }).session(session);
      if (existingVote) {
        throw new AppError('You have already voted on this poll', 400);
      }

      // 3. ADIM: Oy sayısını artır (Mevcut Kod)
      const updatedPost = await Post.findOneAndUpdate(
        { _id: postId, "attachments.pollOptions.id": optionId },
        {
          $inc: { "attachments.$[].pollOptions.$[opt].voteCount": 1, "attachments.$[].pollTotalVotes": 1 }
        },
        {
          arrayFilters: [{ "opt.id": optionId }],
          new: true,
          session
        }
      );

      if (!updatedPost) throw new AppError('Poll option not found', 404);

      // 4. ADIM: Oyu kaydet (Mevcut Kod)
      await PollVote.create([{ post: postId, user: userId, optionId }], { session });

      return updatedPost;
    });
  }

  /**
   * GÖNDERİ SİLME
   */


  async deletePost(userId: string, postId: string) {
    return this.withTransaction(async (session) => {
      const post = await Post.findById(postId).session(session);
      if (!post) throw new AppError('Post not found', 404);

      if (post.author.toString() !== userId.toString()) {
        throw new AppError('You are not authorized to delete this post', 403);
      }

      // Soft Delete (Önerilen)
      post.isDeleted = true;
      await post.save({ session });

      // 1. Kullanıcı İstatistiklerini Düşür
      let imageCount = 0;
      let videoCount = 0;
      if (post.attachments) {
        post.attachments.forEach((att: any) => {
          if (att.type === 'Image') imageCount++;
          if (att.type === 'Video') videoCount++;
        });
      }

      await User.findByIdAndUpdate(userId, {
        $inc: {
          'stats.postsCount': -1,
          'stats.photosCount': -imageCount,
          'stats.videosCount': -videoCount
        }
      }).session(session);

      // 2. KRİTİK EKLEME: Eğer bu bir Yorumsa, üst postun yorum sayısını düşür
      if (post.replyTo) {
        await Post.findByIdAndUpdate(post.replyTo, { $inc: { 'stats.repliesCount': -1 } }).session(session);
        // Eğer rootPost varsa (performans için tutuyorduk) onu da düşür
        if (post.rootPost && post.rootPost.toString() !== post.replyTo.toString()) {
          await Post.findByIdAndUpdate(post.rootPost, { $inc: { 'stats.repliesCount': -1 } }).session(session);
        }
      }

      // 3. KRİTİK EKLEME: Eğer bu bir Alıntı (Quote) ise, orijinal postun repost/quote sayısını düşür
      if (post.repostOf) {
        await Post.findByIdAndUpdate(post.repostOf, {
          $inc: { 'stats.repostsCount': -1, 'stats.quotesCount': -1 }
        }).session(session);
      }
    });
  }
  /**
     * ANA AKIŞ (FEED) GETİRME
     * Güncelleme: Repost/Quote detayları eklendi.
     */
  async getFeed(userId: string | undefined, skip: number, limit: number) {
    // Pipeline adımlarını ortak kullanmak için değişkene atıyoruz
    const pipeline: any[] = [
      { $match: { replyTo: null, isDeleted: false, visibility: 'public' } },
      { $sort: { createdAt: -1 } },
      { $skip: skip },
      { $limit: limit },

      // 1. Post Yazarını Çek
      {
        $lookup: {
          from: 'users',
          localField: 'author',
          foreignField: '_id',
          as: 'authorDetails'
        }
      },
      { $unwind: '$authorDetails' },

      // --- YENİ BÖLÜM BAŞLANGICI: REPOST DETAYLARI ---
      // 2. Repost edilen (Alıntılanan) Postu Çek
      {
        $lookup: {
          from: 'posts',
          localField: 'repostOf',
          foreignField: '_id',
          as: 'repostDetails'
        }
      },
      { $unwind: { path: '$repostDetails', preserveNullAndEmptyArrays: true } },

      // 3. Repost edilen Postun Yazarını Çek (İç içe lookup yerine sıralı lookup)
      {
        $lookup: {
          from: 'users',
          localField: 'repostDetails.author',
          foreignField: '_id',
          as: 'repostAuthorDetails'
        }
      },
      { $unwind: { path: '$repostAuthorDetails', preserveNullAndEmptyArrays: true } },
      // --- YENİ BÖLÜM BİTİŞİ ---

      // 4. (Opsiyonel) Auth User Varsa Oyları Çek
      ...(userId ? [
        {
          $lookup: {
            from: 'votes',
            let: { postId: '$_id' },
            pipeline: [
              { $match: { $expr: { $and: [{ $eq: ['$post', '$$postId'] }, { $eq: ['$user', new mongoose.Types.ObjectId(userId)] }] } } },
              { $project: { type: 1, _id: 0 } }
            ],
            as: 'myVoteData'
          }
        },
        {
          $lookup: {
            from: 'pollvotes',
            let: { postId: '$_id' },
            pipeline: [
              { $match: { $expr: { $and: [{ $eq: ['$post', '$$postId'] }, { $eq: ['$user', new mongoose.Types.ObjectId(userId)] }] } } },
              { $project: { optionId: 1, _id: 0 } }
            ],
            as: 'myPollVoteData'
          }
        },
        // Kullanıcı bunu repost etmiş mi?
        {
          $lookup: {
            from: 'posts',
            let: { postId: '$_id' },
            pipeline: [
              { $match: { $expr: { $and: [{ $eq: ['$repostOf', '$$postId'] }, { $eq: ['$author', new mongoose.Types.ObjectId(userId)] }, { $eq: ['$isDeleted', false] }] } } },
              { $limit: 1 }
            ],
            as: 'myRepostStatus'
          }
        }
      ] : []),

      // 5. PROJEKSİYON (Sonuç Şekillendirme)
      {
        $project: {
          text: 1,
          attachments: 1,
          stats: 1,
          createdAt: 1,
          location: 1,
          hashtags: 1,

          // Ana Yazar
          'author._id': '$authorDetails._id',
          'author.username': '$authorDetails.username',
          'author.firstName': '$authorDetails.firstName',
          'author.lastName': '$authorDetails.lastName',
          'author.fullName': { $concat: ['$authorDetails.firstName', ' ', { $ifNull: ['$authorDetails.lastName', ''] }] },
          'author.profileImage': '$authorDetails.profileImage',
          'author.isPremium': '$authorDetails.isPremium',
          'author.isVerified': '$authorDetails.isVerified',

          // Auth Verileri
          myVote: userId ? { $ifNull: [{ $arrayElemAt: ['$myVoteData.type', 0] }, null] } : { $literal: null },
          myPollVoteOptionId: userId ? { $ifNull: [{ $arrayElemAt: ['$myPollVoteData.optionId', 0] }, null] } : { $literal: null },
          isReposted: userId ? { $gt: [{ $size: '$myRepostStatus' }, 0] } : { $literal: false },

          // --- KRİTİK GÜNCELLEME BURADA ---
          repostOf: 1, // Artık ID olarak geliyor

          // Frontend'deki "quotedPost" alanı için detaylı obje oluşturuyoruz
          quotedPost: {
            $cond: {
              if: { $ifNull: ['$repostDetails', false] },
              then: {
                _id: '$repostDetails._id',
                text: '$repostDetails.text',
                attachments: '$repostDetails.attachments',
                createdAt: '$repostDetails.createdAt',
                stats: '$repostDetails.stats',
                author: {
                  _id: '$repostAuthorDetails._id',
                  username: '$repostAuthorDetails.username',
                  firstName: '$repostAuthorDetails.firstName',
                  lastName: '$repostAuthorDetails.lastName',
                  fullName: { $concat: ['$repostAuthorDetails.firstName', ' ', { $ifNull: ['$repostAuthorDetails.lastName', ''] }] },
                  profileImage: '$repostAuthorDetails.profileImage',
                  isVerified: '$repostAuthorDetails.isVerified'
                }
              },
              else: null
            }
          }
        }
      }
    ];

    return Post.aggregate(pipeline);
  }
  // --- PRIVATE HELPERS ---

  private processAttachments(data: any, files: Express.Multer.File[]) {
    const processedAttachments: any[] = [];

    // Anket İşleme
    if (data.pollQuestion && data.pollOptions) {
      let optionsParsed: string[] = [];
      if (typeof data.pollOptions === 'string') {
        try { optionsParsed = JSON.parse(data.pollOptions); }
        catch (e) { optionsParsed = [data.pollOptions]; }
      } else if (Array.isArray(data.pollOptions)) {
        optionsParsed = data.pollOptions;
      }

      // Anket Süresi Hesaplama (Yeni Eklenen Kısım)
      let pollEndsAt: Date | undefined;

      // Frontend'den "pollDuration" adında saat bilgisi (örn: "24", "1", "72") gelmeli
      if (data.pollDuration) {
        const minutes = parseInt(data.pollDuration, 10);

        // Geçerli bir sayıysa ve 0'dan büyükse hesapla
        if (!isNaN(minutes) && minutes > 0) {
          // DEĞİŞİKLİK BURADA:
          // Eski: hours * 60 * 60 * 1000 (Saat hesabıydı)
          // Yeni: minutes * 60 * 1000 (Dakika hesabı: Dakika * Saniye * Milisaniye)
          pollEndsAt = new Date(Date.now() + minutes * 60 * 1000);
        }
      }

      if (optionsParsed.length >= 2) {
        processedAttachments.push({
          type: 'Poll',
          pollQuestion: data.pollQuestion,
          pollOptions: optionsParsed.map(opt => ({
            id: uuidv4(),
            text: opt,
            voteCount: 0
          })),
          pollTotalVotes: 0,
          pollEndsAt: pollEndsAt
        });
      }
    }

    // Dosya İşleme
    if (files && files.length > 0) {
      files.forEach(file => {
        const type = file.mimetype.startsWith('video') ? 'Video' : 'Image';
        const fileUrl = `uploads/${file.filename}`;
        processedAttachments.push({ type, url: fileUrl, aspectRatio: 1.0 });
      });
    }

    return processedAttachments;
  }

  private async updateReplyStats(parentId: string, rootPostId: string | null, session: ClientSession) {
    await Post.findByIdAndUpdate(parentId, { $inc: { 'stats.repliesCount': 1 } }).session(session);
    if (rootPostId && parentId !== rootPostId.toString()) {
      await Post.findByIdAndUpdate(rootPostId, { $inc: { 'stats.repliesCount': 1 } }).session(session);
    }
  }

  /**
     * REDDIT TARZI AĞAÇ YAPISI (Thread View)
     * Bir post ve ona bağlı tüm alt yorumları hiyerarşik olarak getirir.
     */
  async getPostThread(userId: string | undefined, postId: string) {
    const targetPost = await Post.findById(postId).select('rootPost replyTo').lean();
    if (!targetPost) throw new AppError('Post not found', 404);

    const rootId = targetPost.rootPost || targetPost._id;

    // OPTİMİZASYON: 
    // 1. Sadece gerekli alanları çek (select).
    // 2. Limit koy (Örn: Bir thread'de max 1000 yorum çekilsin, fazlası için "Load More" mantığı gerekir).
    // 3. Sıralama: Eskiden yeniye (Kronolojik akış).

    const allPosts = await Post.find({
      $or: [{ _id: rootId }, { rootPost: rootId }],
      isDeleted: false,
    })
      .select('text author createdAt replyTo rootPost stats attachments isEdited') // Performans için sadece bunlar
      .sort({ createdAt: 1 })
      .limit(1000) // Safety Limit
      .populate('author', 'username firstName lastName profileImage isVerified')
      .lean();

    const postMap: any = {};

    // Referans Map oluştur
    allPosts.forEach((post: any) => {
      post.replies = [];
      postMap[post._id.toString()] = post;
    });

    // Ağacı kur
    allPosts.forEach((post: any) => {
      if (post.replyTo && postMap[post.replyTo.toString()]) {
        postMap[post.replyTo.toString()].replies.push(post);
      }
    });

    // A. Hedef Postu Map içinden çek (İçi dolu haliyle)
    const targetNode = postMap[postId];
    if (!targetNode) return []; // Hata koruması

    // B. Ataları (Ancestors) bulmak için yukarı tırman
    const chain: any[] = [];
    let current = targetNode;

    // Yukarı doğru çık (Target -> Parent -> ... -> Root)
    while (current.replyTo && postMap[current.replyTo.toString()]) {
      const parent = postMap[current.replyTo.toString()];
      chain.unshift(parent); // Listenin başına ekle (Böylece Root en başa gelir)
      current = parent;
    }
    // C. Temizlik Yap:
    // Ataların 'replies' kısmını boşaltmalıyız. Çünkü ataların diğer çocuklarını (target'ın kardeşlerini)
    // göstermek istemiyoruz, sadece target'a giden yolu (context) göstermek istiyoruz.
    chain.forEach(ancestor => {
      // Frontend'de recursive yapı bozulmasın diye replies'i null değil boş dizi yapıyoruz.
      // Amaç: Ekranda sadece "Düz Çizgi" oluşsun.
      ancestor.replies = [];
    });

    // D. Zinciri ve Hedef Postu birleştir
    // Sonuç: [Root, Parent, Target(Full Dolu)]
    return [...chain, targetNode];
  }

  private async handleMentions(text: string, senderId: string, postId: string) {
    // Basit regex: @username (sadece harf, sayı ve alt çizgi)
    const mentions = text.match(/@\w+/g);
    if (!mentions) return;

    // Tekrar edenleri temizle ve @ işaretini kaldır
    const uniqueUsernames = [...new Set(mentions.map(m => m.substring(1)))];

    // Kullanıcıları bul
    const users = await User.find({ username: { $in: uniqueUsernames } }).select('_id');

    users.forEach(user => {
      notificationService.sendNotification(
        user._id.toString(),
        senderId,
        'mention',
        postId,
        text
      );
    });
  }
}

export const postService = new PostService();