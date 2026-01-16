import express from 'express';
import * as userController from '../controllers/userController';
import { protect } from '../middlewares/authMiddleware';
import { validate } from '../middlewares/validationMiddleware';
import { reportUserSchema } from '../validations/userValidation';

const router = express.Router();

/**
 * 🛡️ GÜVENLİK KATMANI
 * Tüm kullanıcı işlemleri için oturum açılmış olmalıdır.
 */
router.use(protect);

/**
 * ---------------------------------------------------------------------------
 * 1. GENEL KULLANICI İŞLEMLERİ (PARAMETRESİZ)
 * :userId gibi dinamik parametrelerle çakışmaması için bu rotalar üstte olmalıdır.
 * ---------------------------------------------------------------------------
 */

// Kullanıcı Arama
// GET /api/users/search?query=ahmet
router.get('/search', userController.searchUsers);

// Kaydedilen Gönderiler (Bookmarks)
// GET /api/users/bookmarks?page=1
router.get('/bookmarks', userController.getBookmarks);

// Bookmark Ekle/Çıkar (Toggle)
// POST /api/users/bookmarks/:postId
router.post('/bookmarks/:postId', userController.toggleBookmark);

// Takip İstekleri (Gelenler)
// GET /api/users/requests
router.get('/requests', userController.getFollowRequests);

// Takip İsteğini Kabul Et
// POST /api/users/requests/:userId/accept
router.post('/requests/:userId/accept', userController.acceptFollowRequest);

// Takip İsteğini Reddet
// POST /api/users/requests/:userId/reject
router.post('/requests/:userId/reject', userController.rejectFollowRequest);

/**
 * ---------------------------------------------------------------------------
 * 2. KULLANICI ETKİLEŞİMLERİ (ID PARAMETRELİ)
 * ---------------------------------------------------------------------------
 */

// Profil Detayı (Public View)
// GET /api/users/:userId
router.get('/:userId', userController.getUserProfile);

// Takip Et / Takipten Çık (Toggle)
// POST /api/users/:userId/follow
router.post('/:userId/follow', userController.toggleFollow);

// Takipçileri Listele
// GET /api/users/:userId/followers
router.get('/:userId/followers', userController.getFollowers);

// Takip Edilenleri Listele
// GET /api/users/:userId/following
router.get('/:userId/following', userController.getFollowing);

// Kullanıcıyı Engelle / Engeli Kaldır
// POST /api/users/:userId/block
router.post('/:userId/block', userController.blockUser);

// Kullanıcıyı Şikayet Et (Güvenlik)
// POST /api/users/:userId/report
router.post('/:userId/report', validate(reportUserSchema), userController.reportUser);

// (Opsiyonel) Kullanıcıya özel not ekle / takma ad ver
// POST /api/users/:userId/note
// router.post('/:userId/note', userController.setUserNote);

export default router;