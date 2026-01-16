import { Request, Response, NextFunction } from 'express';
import Post from '../models/Post';
import Vote from '../models/Vote';
import { postService } from '../services/postService';
import { AppError } from '../utils/appError';
import { signUrl } from '../utils/urlSigner';


// ReDoS Koruması için Helper
function escapeRegex(text: string) {
  return text.replace(/[-[\]{}()*+?.,\\^$|#\s]/g, '\\$&');
}

/**
 * YARDIMCI FONKSİYON: Post içindeki medya URL'lerini imzalar.
 * (View Logic olduğu için Controller'da kalması uygundur)
 */
const signPostAttachments = (post: any) => {
  // Post lean() ile geldiyse toObject yoktur, direkt kendisi objedir.
  // Mongoose dökümanı ise .toObject() ile çevrilmelidir.
  const postObj = (typeof post.toObject === 'function') ? post.toObject() : post;

  if (!postObj.attachments || postObj.attachments.length === 0) return postObj;

  const signedAttachments = postObj.attachments.map((att: any) => {
    if (att.type === 'Poll') return att;
    if (!att.url) return att;

    const filename = att.url.split('/').pop();
    if (!filename) return att;

    const signedUrl = signUrl(filename);

    let finalSignedUrl = signedUrl;
    if (process.env.BASE_URL) {
      // UrlSigner domain içermiyorsa ekle, içeriyorsa replace et
      finalSignedUrl = signedUrl.startsWith('http')
        ? signedUrl.replace(/^(https?:\/\/[^\/]+)/, process.env.BASE_URL)
        : `${process.env.BASE_URL}${signedUrl}`;
    }

    return { ...att, url: finalSignedUrl };
  });

  return { ...postObj, attachments: signedAttachments };
};

/**
 * 1. YENİ GÖNDERİ OLUŞTUR
 */
export const createPost = async (req: Request, res: Response, next: NextFunction) => {
  try {
    const files = req.files as Express.Multer.File[];
    const newPost = await postService.createPost(req.user!._id.toString(), req.body, files);
    const signedPost = signPostAttachments(newPost);
    res.status(201).json({ success: true, data: signedPost });
  } catch (error) {
    next(error);
  }
};

/**
 * 2. YORUM YAP
 */
export const replyToPost = async (req: Request, res: Response, next: NextFunction) => {
  try {
    const { postId } = req.params;
    const parentPost = await Post.findById(postId); // Basit okuma olduğu için direkt model
    if (!parentPost) throw new AppError('Post not found', 404);

    const replyData = {
      ...req.body,
      replyTo: postId,
      rootPost: parentPost.rootPost || parentPost._id
    };

    // Service reuse! createPost mantığını yeniden kullanıyoruz
    const newReply = await postService.createPost(req.user!._id.toString(), replyData, []); // Dosya yoksa url boş

    const signedReply = signPostAttachments(newReply);
    res.status(201).json({ success: true, data: signedReply });
  } catch (error) {
    next(error);
  }
};

/**
 * 3. ANA AKIŞ (Feed)
 */
export const getFeed = async (req: Request, res: Response, next: NextFunction) => {
  try {
    const page = parseInt(req.query.page as string) || 1;
    const limit = 10;
    const skip = (page - 1) * limit;

    const posts = await postService.getFeed(req.user?._id.toString(), skip, limit);

    // İmzala ve Anket durumunu işle
    const processedPosts = posts.map(post => {
      let signed = signPostAttachments(post);
      // Frontend için votedOptionId ekle
      if (post.myPollVoteOptionId && signed.attachments) {
        signed.attachments = signed.attachments.map((att: any) => {
          if (att.type === 'Poll') return { ...att, votedOptionId: post.myPollVoteOptionId };
          return att;
        });
      }
      delete post.myPollVoteOptionId; // Temizlik
      return signed;
    });

    res.status(200).json({ success: true, count: processedPosts.length, data: processedPosts });
  } catch (error) {
    next(error);
  }
};

/**
 * 4. OYLAMA (Like / Dislike)
 */
export const toggleVote = async (req: Request, res: Response, next: NextFunction) => {
  try {
    const { postId } = req.params;
    const { type } = req.body; // 'like' or 'dislike'

    const result = await postService.toggleVote(req.user!._id.toString(), postId, type);

    res.status(200).json({
      success: true,
      stats: result.stats,
      myVote: result.myVote,
      isLiked: result.myVote === 'like',
      isDisliked: result.myVote === 'dislike'
    });
  } catch (error) {
    next(error);
  }
};

/**
 * 12. REPOST / ALINTI
 */
export const repostPost = async (req: Request, res: Response, next: NextFunction) => {
  try {
    const { postId } = req.params;
    const { text } = req.body;
    const userId = req.user!._id;

    // Önce post var mı kontrol et (Basit check)
    const originalPost = await Post.findById(postId);
    if (!originalPost) throw new AppError('Post not found', 404);

    if (text) {
      // Quote (Alıntı) -> Aslında bir CreatePost işlemidir
      const quoteData = { text, repostOf: postId, visibility: 'public' };
      await postService.createPost(userId.toString(), quoteData, []); // Dosya yok

      const updatedOriginal = await Post.findById(postId).select('stats');
      res.status(200).json({ success: true, stats: updatedOriginal?.stats, isReposted: true });
    } else {
      // Repost (Toggle) -> Service halleder
      const result = await postService.toggleRepost(userId.toString(), postId);
      const updatedOriginal = await Post.findById(postId).select('stats');
      res.status(200).json({ success: true, stats: updatedOriginal?.stats, ...result });
    }
  } catch (error) {
    next(error);
  }
};

/**
 * 7. GÖNDERİ SİL
 */
export const deletePost = async (req: Request, res: Response, next: NextFunction) => {
  try {
    await postService.deletePost(req.user!._id.toString(), req.params.postId);
    res.status(200).json({ success: true, message: 'Post deleted successfully' });
  } catch (error) {
    next(error);
  }
};

/**
 * ANKET OYLAMA
 */
export const votePoll = async (req: Request, res: Response, next: NextFunction) => {
  try {
    const { postId } = req.params;
    const { optionId } = req.body;

    const updatedPost = await postService.votePoll(req.user!._id.toString(), postId, optionId);

    res.status(200).json({
      success: true,
      data: {
        stats: updatedPost.stats,
        pollUpdates: updatedPost.attachments.find(a => a.type === 'Poll')
      }
    });
  } catch (error) {
    next(error);
  }
};


export const searchPosts = async (req: Request, res: Response, next: NextFunction) => {
  try {
    const { query } = req.query;
    const page = parseInt(req.query.page as string) || 1;
    const limit = 20;
    const skip = (page - 1) * limit;

    if (!query) {
      throw new AppError('Search query is required', 400);
    }

    const searchStr = query as string;
    // Güvenlik: Özel karakterleri kaçış dizisine al
    const escapedQuery = escapeRegex(searchStr.replace(/#/g, '').trim());

    if (!escapedQuery) {
      return res.status(200).json({ success: true, count: 0, data: [] });
    }

    const posts = await Post.find({
      isDeleted: false,
      visibility: 'public',
      $or: [
        { text: { $regex: escapedQuery, $options: 'i' } },
        { hashtags: { $in: [escapedQuery.toLowerCase()] } }
      ]
    })
      .sort({ createdAt: -1 })
      .skip(skip)
      .limit(limit)
      .populate('author', 'username firstName lastName profileImage isVerified')
      .lean();

    const signedPosts = posts.map(post => signPostAttachments(post));

    res.status(200).json({ success: true, count: signedPosts.length, data: signedPosts });
  } catch (error) {
    next(error);
  }
};

/**
 * 10. TREND HASHTAGLER
 */
export const getTrendingHashtags = async (req: Request, res: Response, next: NextFunction) => {
  try {
    // 1. ADIM: 24 saat öncesinin tarihini hesaplıyoruz.
    const twentyFourHoursAgo = new Date(Date.now() - 24 * 60 * 60 * 1000);

    const STOPWORDS = [
      've', 'veya', 'ile', 'bir', 'bu', 'şu', 'o', 'ama', 'fakat', 'lakin',
      'da', 'de', 'ki', 'mi', 'mu', 'ben', 'sen', 'biz', 'siz', 'onlar',
      'diye', 'için', 'gibi', 'kadar', 'sonra', 'önce', 'var', 'yok',
      'the', 'and', 'is', 'are', 'a', 'an', 'to', 'for', 'in', 'on', 'at', 'of', 'it', 'that'
    ];

    const trends = await Post.aggregate([
      {
        $match: {
          isDeleted: false,
          visibility: 'public',
          text: { $exists: true, $ne: '' },
          createdAt: { $gte: twentyFourHoursAgo }
        }
      },
      {
        $project: {
          allWords: {
            $concatArrays: [
              { $ifNull: ["$hashtags", []] },
              {
                $map: {
                  input: { $split: [{ $toLower: "$text" }, " "] },
                  as: "word",
                  in: {
                    $trim: { input: "$$word", chars: " .,!?:;\"'()[]{}-#\n\t" }
                  }
                }
              }
            ]
          }
        }
      },
      { $unwind: "$allWords" },
      {
        $match: {
          allWords: {
            $nin: ["", ...STOPWORDS],
            $not: { $regex: /^\d+$/ }
          },
          $expr: { $gt: [{ $strLenCP: "$allWords" }, 2] }
        }
      },
      {
        $group: {
          _id: "$allWords",
          count: { $sum: 1 }
        }
      },
      { $sort: { count: -1 } },
      { $limit: 30 },
      {
        $project: {
          _id: 0,
          tag: {
            $cond: {
              if: { $regexMatch: { input: "$_id", regex: /^#/ } },
              then: "$_id",
              else: { $concat: ["#", "$_id"] }
            }
          },
          count: 1
        }
      }
    ]);

    res.status(200).json({ success: true, data: trends });
  } catch (error) {
    next(error);
  }
};

/**
 * 11. SADECE YORUMLARI GETİR
 */
export const getPostReplies = async (req: Request, res: Response, next: NextFunction) => {
  try {
    const { postId } = req.params;
    const page = parseInt(req.query.page as string) || 1;
    const limit = 10;
    const skip = (page - 1) * limit;

    const replies = await Post.find({ replyTo: postId, isDeleted: false })
      .sort({ createdAt: 1 })
      .skip(skip)
      .limit(limit)
      .populate('author', 'username firstName lastName profileImage isVerified')
      .lean();

    // İmzala
    const signedReplies = replies.map(reply => signPostAttachments(reply));

    res.status(200).json({ success: true, count: signedReplies.length, data: signedReplies });
  } catch (error) {
    next(error);
  }
};

export const getUserPosts = async (req: Request, res: Response, next: NextFunction) => {
  try {
    const { userId } = req.params;
    const { type } = req.query;
    const page = parseInt(req.query.page as string) || 1;
    const limit = 12;
    const skip = (page - 1) * limit;

    const query: any = {
      author: userId,
      isDeleted: false,
      replyTo: null
    };

    if (type === 'video') query['attachments.type'] = 'Video';
    else if (type === 'image') query['attachments.type'] = 'Image';

    const posts = await Post.find(query)
      .sort({ createdAt: -1 })
      .skip(skip)
      .limit(limit)
      .select('attachments text stats createdAt')
      .lean();

    // İmzala
    const signedPosts = posts.map(post => signPostAttachments(post));

    res.status(200).json({ success: true, count: signedPosts.length, data: signedPosts });
  } catch (error) {
    next(error);
  }
};


export const getPostDetails = async (req: Request, res: Response, next: NextFunction) => {
  try {
    const { postId } = req.params;
    const currentUserId = req.user?._id;

    let post = await Post.findById(postId)
      .populate('author', 'username firstName lastName profileImage isPremium isVerified')
      .lean();

    if (!post || post.isDeleted) {
      return next(new AppError('Post not found', 404));
    }

    // Ana postu imzala
    post = signPostAttachments(post);

    let myVote: string | null = null;

    if (currentUserId) {
      const vote = await Vote.findOne({ user: currentUserId, post: postId }).select('type').lean();
      if (vote) myVote = vote.type as string;
    }

    let replies = await Post.find({ replyTo: postId, isDeleted: false })
      .sort({ createdAt: 1 })
      .limit(20)
      .populate('author', 'username firstName lastName profileImage isVerified')
      .lean();

    // Yanıtları da imzala
    replies = replies.map(reply => signPostAttachments(reply));

    res.status(200).json({ success: true, data: { ...post, myVote, replies } });
  } catch (error) {
    next(error);
  }
};

/**
 * YENİ: REDDIT TARZI THREAD GETİR
 * GET /api/posts/:postId/thread
 */
export const getPostThread = async (req: Request, res: Response, next: NextFunction) => {
  try {
    const { postId } = req.params;
    const userId = req.user?._id.toString();

    // Servisten ağacı al
    const threadTree = await postService.getPostThread(userId, postId);

    // Tüm ağacı recursive olarak imzala
    const signedTree = threadTree.map(post => recursiveSignAttachments(post));

    res.status(200).json({
      success: true,
      data: signedTree // Genelde array döner: [RootPost { replies: [...] }]
    });
  } catch (error) {
    next(error);
  }
};

/**
 * YARDIMCI: Recursive URL İmzalayıcı
 * Ağaç yapısındaki tüm düğümleri gezer ve resim linklerini imzalar.
 */
const recursiveSignAttachments = (post: any): any => {
  // 1. Önce mevcut postu imzala
  let signedPost = signPostAttachments(post);

  // 2. Eğer alt yorumları varsa, onları da dön ve imzala
  if (signedPost.replies && signedPost.replies.length > 0) {
    signedPost.replies = signedPost.replies.map((reply: any) => recursiveSignAttachments(reply));
  }

  return signedPost;
};