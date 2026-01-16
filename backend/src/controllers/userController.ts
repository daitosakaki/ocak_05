import { Request, Response, NextFunction } from 'express';
import Bookmark from '../models/Bookmark';
import User from '../models/User';
import Follow from '../models/Follow';
import Post from '../models/Post';
import { AppError } from '../utils/appError';
import mongoose, { ClientSession } from 'mongoose';
import { notificationService } from '../services/notificationService';

function escapeRegex(text: string) {
    return text.replace(/[-[\]{}()*+?.,\\^$|#\s]/g, '\\$&');
}

/**
 * 1. KULLANICI ARAMA
 * GET /api/users/search?query=ahmet
 */
export const searchUsers = async (req: Request, res: Response, next: NextFunction) => {
    try {
        const { query } = req.query;
        if (!query || typeof query !== 'string') {
            return next(new AppError('Search query is required', 400));
        }

        const safeQuery = escapeRegex(query);

        const users = await User.find({
            $or: [
                { username: { $regex: safeQuery, $options: 'i' } },
                { firstName: { $regex: safeQuery, $options: 'i' } },
                { lastName: { $regex: safeQuery, $options: 'i' } }
            ],
            isActive: true,
            isDeleted: { $ne: true }
        })
            .select('username firstName lastName profileImage isVerified publicKey')
            .limit(20);

        res.status(200).json({ success: true, count: users.length, data: users });
    } catch (error) {
        next(error);
    }
};

/**
 * 2. PROFİL DETAYI * GET /api/users/:userId
 * 1. Engel varsa -> Erişim Reddi veya Kısıtlı Görünüm
 * 2. Kendi profilim -> Tam Erişim
 * 3. Gizli Hesap AND Takipçi Değil -> Kısıtlı Erişim (Sadece özet bilgi)
 * 4. Gizli Hesap AND Takipçi -> Tam Erişim
 * 5. Herkese Açık -> Tam Erişim
 */
export const getUserProfile = async (req: Request, res: Response, next: NextFunction) => {
    try {
        const { userId } = req.params;
        const currentUserId = req.user?._id; // Auth middleware'den gelen ID

        // Hedef kullanıcıyı çek (Password ve hassas veriler hariç)
        const targetUser = await User.findById(userId)
            .select('-firebaseUid -fcmTokens -email -phone -password -__v -subscriptionHistory')
            .lean();

        if (!targetUser) {
            return next(new AppError('User not found', 404));
        }

        let isMe = false;
        let isFollowing = false;
        let isBlocked = false;
        let isBlocking = false; // Ben onu engelledim mi?
        let isRequested = false;
        let canViewFullProfile = false;

        if (currentUserId) {
            isMe = currentUserId.toString() === userId;

            if (isMe) {
                // Kendi profilimizse her şeyi görebiliriz
                canViewFullProfile = true;
            } else {
                // 1. ENGEL KONTROLÜ (İki Yönlü)
                // Mevcut kullanıcının engellediklerini çekelim
                const currentUser = await User.findById(currentUserId).select('blockedUsers');

                // Ben onu engelledim mi?
                isBlocking = currentUser?.blockedUsers?.some(id => id.toString() === userId) || false;

                // O beni engelledi mi? (TargetUser'ın blockedUsers listesinden)
                // Not: targetUser.blockedUsers string array mi ObjectId array mi kontrol edilmeli, toString() güvenlidir.
                isBlocked = targetUser.blockedUsers?.some((id: any) => id.toString() === currentUserId.toString()) || false;

                if (isBlocked || isBlocking) {
                    // Engel durumu varsa, sadece çok temel bilgileri dönüp işlemi bitirebiliriz
                    // Veya 403 dönebiliriz. Genelde "User not found" veya kısıtlı obje dönülür.
                    return res.status(200).json({
                        success: true,
                        data: {
                            _id: targetUser._id,
                            username: targetUser.username,
                            firstName: targetUser.firstName, // Block durumunda bazen isim yerine "Instagram User" yazar, tercihinize kalmış.
                            profileImage: targetUser.profileImage, // Genelde default avatar gösterilir
                            isBlocked: true,
                            isBlocking: isBlocking,
                            accessLevel: 'blocked'
                        }
                    });
                }

                // 2. İLİŞKİ DURUMU (Takip)
                const followStatus = await Follow.findOne({
                    follower: currentUserId,
                    following: userId
                }).select('status');

                if (followStatus) {
                    if (followStatus.status === 'accepted') isFollowing = true;
                    if (followStatus.status === 'pending') isRequested = true;
                }

                // 3. GİZLİLİK KONTROLÜ
                // Hesap Gizli mi?
                const isPrivateAccount = targetUser.settings?.isPrivateAccount || false;

                // Tam profili görebilir mi?
                // Hesap herkese açıksa VEYA (Gizliyse VE Takip Ediliyorsa)
                if (!isPrivateAccount || (isPrivateAccount && isFollowing)) {
                    canViewFullProfile = true;
                }
            }
        } else {
            // Login olmamış kullanıcı (Public API erişimi varsa)
            const isPrivateAccount = targetUser.settings?.isPrivateAccount || false;
            if (!isPrivateAccount) canViewFullProfile = true;
        }

        // --- RESPONSE HAZIRLAMA ---

        if (canViewFullProfile) {
            // TAM ERİŞİM: Tüm veriyi gönder
            res.status(200).json({
                success: true,
                data: {
                    ...targetUser,
                    isMe,
                    isFollowing,
                    isRequested,
                    isBlocked,
                    accessLevel: 'full'
                }
            });
        } else {
            // KISITLI ERİŞİM (Gizli Hesap ve Takip etmiyoruz):
            // Sadece 'public' olması gereken verileri seç
            const limitedProfile = {
                _id: targetUser._id,
                username: targetUser.username,
                firstName: targetUser.firstName,
                lastName: targetUser.lastName,
                profileImage: targetUser.profileImage,
                headerImage: targetUser.headerImage, // İsteğe bağlı
                bio: targetUser.bio,
                isVerified: targetUser.isVerified,
                stats: targetUser.stats, // Takipçi sayıları genelde görünür, istenirse gizlenebilir
                settings: {
                    isPrivateAccount: true // Frontend kilit işareti koyabilsin diye
                },
                // İlişki durumları
                isMe,
                isFollowing,
                isRequested,
                isBlocked,
                accessLevel: 'limited' // Frontend'e gönderileri çekmemesi gerektiğini söyler
            };

            res.status(200).json({
                success: true,
                data: limitedProfile
            });
        }

    } catch (error) {
        next(error);
    }
};

/**
 * 3. TAKİP ET / TAKİPTEN ÇIK (Toggle)
 * POST /api/users/:userId/follow
 */
export const toggleFollow = async (req: Request, res: Response, next: NextFunction) => {
    const session = await mongoose.startSession();
    session.startTransaction();

    try {
        const { userId } = req.params; // Takip edilecek kişi
        const currentUserId = req.user!._id; // Ben

        if (userId === currentUserId.toString()) {
            throw new AppError('You cannot follow yourself', 400);
        }

        const targetUser = await User.findById(userId).session(session);
        if (!targetUser) throw new AppError('User not found', 404);

        // Mevcut durum nedir?
        const existingFollow = await Follow.findOne({
            follower: currentUserId,
            following: userId
        }).session(session);

        if (existingFollow) {
            // --- UNFOLLOW ---
            // Kaydı sil
            await Follow.deleteOne({ _id: existingFollow._id }).session(session);

            // İstatistikleri düşür
            if (existingFollow.status === 'accepted') {
                await User.findByIdAndUpdate(currentUserId, { $inc: { 'stats.followingCount': -1 } }).session(session);
                await User.findByIdAndUpdate(userId, { $inc: { 'stats.followersCount': -1 } }).session(session);
            }

            await session.commitTransaction();
            res.status(200).json({ success: true, message: 'Unfollowed', status: 'none' });
        } else {
            // --- FOLLOW ---
            // Gizli hesap mı?
            const isPrivate = targetUser.settings.isPrivateAccount;
            const status = isPrivate ? 'pending' : 'accepted';

            await Follow.create([{
                follower: currentUserId,
                following: userId,
                status: status,
                acceptedAt: isPrivate ? undefined : new Date()
            }], { session });

            if (!isPrivate) {
                // İstatistikleri artır
                await User.findByIdAndUpdate(currentUserId, { $inc: { 'stats.followingCount': 1 } }).session(session);
                await User.findByIdAndUpdate(userId, { $inc: { 'stats.followersCount': 1 } }).session(session);
                notificationService.sendNotification(userId, currentUserId.toString(), 'follow');
                await session.commitTransaction();
                res.status(200).json({ success: true, message: 'Followed', status: 'following' });
            } else {
                notificationService.sendNotification(userId, currentUserId.toString(), 'follow_request');
                await session.commitTransaction();
                res.status(200).json({ success: true, message: 'Request sent', status: 'requested' });
            }
        }
    } catch (error) {
        await session.abortTransaction();
        next(error);
    } finally {
        session.endSession();
    }
};

/**
 * 4. TAKİPÇİLERİ LİSTELE
 * GET /api/users/:userId/followers
 */
export const getFollowers = async (req: Request, res: Response, next: NextFunction) => {
    try {
        const { userId } = req.params;
        const page = parseInt(req.query.page as string) || 1;
        const limit = 20;
        const skip = (page - 1) * limit;

        const follows = await Follow.find({ following: userId, status: 'accepted' })
            .populate('follower', 'username firstName lastName profileImage isVerified publicKey')
            .skip(skip)
            .limit(limit)
            .lean();

        const followers = follows.map(f => f.follower); // Sadece user objelerini dön

        res.status(200).json({ success: true, count: followers.length, data: followers });
    } catch (error) {
        next(error);
    }
};

/**
 * 10. TAKİP İSTEKLERİNİ LİSTELE
 * GET /api/users/requests
 */
export const getFollowRequests = async (req: Request, res: Response, next: NextFunction) => {
    try {
        const userId = req.user!._id;
        // Beni takip etmek isteyenler (status: pending)
        const requests = await Follow.find({ following: userId, status: 'pending' })
            .populate('follower', 'username firstName lastName profileImage isVerified')
            .lean();

        // Sadece user verisini formatla
        const data = requests.map(r => ({
            requestId: r._id, // İsteği kabul/red için gerekebilir
            user: r.follower,
            createdAt: r.createdAt
        }));

        res.status(200).json({ success: true, count: data.length, data });
    } catch (error) {
        next(error);
    }
};
/**
 * 11. TAKİP İSTEĞİNİ KABUL ET
 * POST /api/users/requests/:userId/accept
 */
export const acceptFollowRequest = async (req: Request, res: Response, next: NextFunction) => {
    const session = await mongoose.startSession();
    session.startTransaction();
    try {
        const requesterId = req.params.userId;
        const currentUserId = req.user!._id;

        const followDoc = await Follow.findOne({
            follower: requesterId,
            following: currentUserId,
            status: 'pending'
        }).session(session);

        if (!followDoc) throw new AppError('Request not found', 404);

        // Durumu güncelle
        followDoc.status = 'accepted';
        followDoc.acceptedAt = new Date();
        await followDoc.save({ session });

        // Sayaçları güncelle
        await User.findByIdAndUpdate(requesterId, { $inc: { 'stats.followingCount': 1 } }).session(session);
        await User.findByIdAndUpdate(currentUserId, { $inc: { 'stats.followersCount': 1 } }).session(session);

        await session.commitTransaction();
        notificationService.sendNotification(
            requesterId,
            currentUserId.toString(),
            'follow_accept'
        );
        res.status(200).json({ success: true, message: 'Request accepted' });
    } catch (error) {
        await session.abortTransaction();
        next(error);
    } finally {
        session.endSession();
    }
};
/**
 * 12. TAKİP İSTEĞİNİ REDDET
 * POST /api/users/requests/:userId/reject
 */
export const rejectFollowRequest = async (req: Request, res: Response, next: NextFunction) => {
    try {
        const requesterId = req.params.userId;
        const currentUserId = req.user!._id;

        // İsteği direkt sil
        await Follow.findOneAndDelete({
            follower: requesterId,
            following: currentUserId,
            status: 'pending'
        });

        res.status(200).json({ success: true, message: 'Request rejected' });
    } catch (error) {
        next(error);
    }
};

/**
 * 5. TAKİP EDİLENLERİ LİSTELE
 * GET /api/users/:userId/following
 */
export const getFollowing = async (req: Request, res: Response, next: NextFunction) => {
    try {
        const { userId } = req.params;
        const page = parseInt(req.query.page as string) || 1;
        const limit = 20;
        const skip = (page - 1) * limit;

        const follows = await Follow.find({ follower: userId, status: 'accepted' })
            .populate('following', 'username firstName lastName profileImage isVerified publicKey')
            .skip(skip)
            .limit(limit)
            .lean();

        const following = follows.map(f => f.following);

        res.status(200).json({ success: true, count: following.length, data: following });
    } catch (error) {
        next(error);
    }
};

/**
 * 6. KAYDEDİLENLERİ GETİR (Bookmarks)
 * GET /api/users/bookmarks
 */
export const getBookmarks = async (req: Request, res: Response, next: NextFunction) => {
    try {
        const userId = req.user!._id;
        const page = parseInt(req.query.page as string) || 1;
        const limit = 10;
        const skip = (page - 1) * limit;

        // Bookmark koleksiyonunda sorgu yapıyoruz
        const bookmarks = await Bookmark.find({ user: userId })
            .sort({ createdAt: -1 }) // En son eklenen en üstte
            .skip(skip)
            .limit(limit)
            .populate({
                path: 'post',
                select: 'text attachments stats createdAt author',
                populate: { path: 'author', select: 'username firstName lastName profileImage isVerified' }
            })
            .lean();

        // Frontend'e sadece post objelerini dönmek daha temiz olabilir
        // Veya { bookmarkId, post: {...} } şeklinde dönebilirsiniz.
        // Burada direkt post listesi dönüyoruz:
        const posts = bookmarks.map((b: any) => b.post).filter(p => p !== null); // Silinmiş postları filtrele

        res.status(200).json({ success: true, count: posts.length, data: posts });
    } catch (error) {
        next(error);
    }
};

/**
 * 7. BOOKMARK EKLE/ÇIKAR
 * POST /api/users/bookmarks/:postId
 */
export const toggleBookmark = async (req: Request, res: Response, next: NextFunction) => {
    const session = await mongoose.startSession();
    session.startTransaction();

    try {
        const { postId } = req.params;
        const userId = req.user!._id;

        // 1. Post var mı kontrol et (PostService'e taşınabilir ama basit check yeterli)
        const postExists = await Post.exists({ _id: postId });
        if (!postExists) throw new AppError('Post not found', 404);

        // 2. Bookmark var mı?
        const existingBookmark = await Bookmark.findOne({ user: userId, post: postId }).session(session);

        if (existingBookmark) {
            // --- REMOVE BOOKMARK ---
            await Bookmark.deleteOne({ _id: existingBookmark._id }).session(session);

            // Post istatistiğini güncelle
            await Post.findByIdAndUpdate(postId, { $inc: { 'stats.bookmarksCount': -1 } }).session(session);

            // (Opsiyonel) User istatistiğini güncelle
            await User.findByIdAndUpdate(userId, { $inc: { 'stats.bookmarksCount': -1 } }).session(session);

            await session.commitTransaction();
            res.status(200).json({ success: true, message: 'Removed from bookmarks', isBookmarked: false });
        } else {
            // --- ADD BOOKMARK ---
            await Bookmark.create([{ user: userId, post: postId }], { session });

            // Post istatistiğini güncelle
            await Post.findByIdAndUpdate(postId, { $inc: { 'stats.bookmarksCount': 1 } }).session(session);

            // (Opsiyonel) User istatistiğini güncelle
            await User.findByIdAndUpdate(userId, { $inc: { 'stats.bookmarksCount': 1 } }).session(session);

            await session.commitTransaction();
            res.status(200).json({ success: true, message: 'Added to bookmarks', isBookmarked: true });
        }
    } catch (error) {
        await session.abortTransaction();
        next(error);
    } finally {
        session.endSession();
    }
};

/**
 * 8. KULLANICIYI ENGELLE
 * POST /api/users/:userId/block
 */
export const blockUser = async (req: Request, res: Response, next: NextFunction) => {
    const session = await mongoose.startSession();
    session.startTransaction();
    try {
        const { userId } = req.params;
        const currentUserId = req.user!._id;

        if (userId === currentUserId.toString()) {
            throw new AppError('Cannot block yourself', 400);
        }

        const currentUser = await User.findById(currentUserId).session(session);
        const isBlocked = currentUser?.blockedUsers?.some(id => id.toString() === userId);

        if (isBlocked) {
            // Engeli Kaldır
            await User.findByIdAndUpdate(currentUserId, { $pull: { blockedUsers: userId } }).session(session);
            await session.commitTransaction();
            res.status(200).json({ success: true, message: 'User unblocked', isBlocked: false });
        } else {
            // Engelle
            await User.findByIdAndUpdate(currentUserId, { $addToSet: { blockedUsers: userId } }).session(session);

            // Varsa takipleri sil (Karşılıklı)
            // 1. Ben onu takip ediyor muyum? Sil.
            const myFollow = await Follow.findOneAndDelete({ follower: currentUserId, following: userId }).session(session);
            if (myFollow && myFollow.status === 'accepted') {
                await User.findByIdAndUpdate(currentUserId, { $inc: { 'stats.followingCount': -1 } }).session(session);
                await User.findByIdAndUpdate(userId, { $inc: { 'stats.followersCount': -1 } }).session(session);
            }

            // 2. O beni takip ediyor mu? Sil.
            const theirFollow = await Follow.findOneAndDelete({ follower: userId, following: currentUserId }).session(session);
            if (theirFollow && theirFollow.status === 'accepted') {
                await User.findByIdAndUpdate(userId, { $inc: { 'stats.followingCount': -1 } }).session(session);
                await User.findByIdAndUpdate(currentUserId, { $inc: { 'stats.followersCount': -1 } }).session(session);
            }

            await session.commitTransaction();
            res.status(200).json({ success: true, message: 'User blocked', isBlocked: true });
        }
    } catch (error) {
        await session.abortTransaction();
        next(error);
    } finally {
        session.endSession();
    }
};

/**
 * 9. KULLANICIYI ŞİKAYET ET
 * POST /api/users/:userId/report
 */
export const reportUser = async (req: Request, res: Response, next: NextFunction) => {
    try {
        const { userId } = req.params;
        const { reason, description } = req.body;
        console.log(`[REPORT] User ${userId} reported. Reason: ${reason}`);
        res.status(200).json({ success: true, message: 'Report submitted successfully' });
    } catch (error) {
        next(error);
    }
};
