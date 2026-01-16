import express from 'express';
import * as postController from '../controllers/postController';
import { registerView } from '../controllers/viewController';
import { protect } from '../middlewares/authMiddleware';
import { upload } from '../middlewares/uploadMiddleware';
import { validate } from '../middlewares/validationMiddleware';
import { createPostSchema, repostSchema, toggleVoteSchema, votePollSchema } from '../validations/postValidation';

const router = express.Router();

/**
 * 🛡️ GÜVENLİK KATMANI (Middleware)
 * Bu satırdan sonraki tüm rotalar için geçerli bir "Bearer Token" gereklidir.
 */
router.use(protect);

/**
 * ---------------------------------------------------------------------------
 * 1. STATİK VE LİSTELEME ROTALARI (ÖNCELİKLİ)
 * Bu rotalar parametre içermediği veya özel olduğu için en üstte olmalıdır.
 * ---------------------------------------------------------------------------
 */

// Ana Akış (Feed)
// GET /api/posts/feed?page=1
router.get('/feed', postController.getFeed);

// Arama (Metin ve Hashtag)
// GET /api/posts/search?query=flutter
router.get('/search', postController.searchPosts);

// Trend Hashtagler
// GET /api/posts/trending
router.get('/trending', postController.getTrendingHashtags);

// Kullanıcı Profili Gönderileri
// GET /api/posts/user/:userId?type=video
router.get('/user/:userId', postController.getUserPosts);


/**
 * ---------------------------------------------------------------------------
 * 2. POST OLUŞTURMA VE SİLME
 * ---------------------------------------------------------------------------
 */

// Yeni Post Oluştur
// POST /api/posts
// 'attachments' form-data key'i ile dosya yüklemeyi destekler (Max 10 dosya)
router.post('/', upload.array('attachments', 10), validate(createPostSchema), postController.createPost);

// Post Silme
// DELETE /api/posts/:postId
router.delete('/:postId', postController.deletePost);


/**
 * ---------------------------------------------------------------------------
 * 3. ETKİLEŞİMLER (INTERACTIONS)
 * Belirli bir post ID'sine bağlı işlemler.
 * ---------------------------------------------------------------------------
 */

// Oylama (Like / Dislike)
// POST /api/posts/:postId/vote
router.post('/:postId/vote', validate(toggleVoteSchema), postController.toggleVote);

// Repost / Alıntı Yapma (Quote)
// POST /api/posts/:postId/repost
router.post('/:postId/repost', validate(repostSchema), postController.repostPost);

// Yanıt Verme (Reply)
// POST /api/posts/:postId/reply
// Not: Yanıtlar da 'createPost' mantığını kullandığı için aynı şemayı kullanabilir.
router.post('/:postId/reply', validate(createPostSchema), postController.replyToPost);

router.post('/:postId/poll/vote', validate(votePollSchema), postController.votePoll);

// Görüntülenme Sayma
// POST /api/posts/:postId/view
router.post('/:postId/view', registerView);


/**
 * ---------------------------------------------------------------------------
 * 4. DETAY VE ALT VERİLER (PARAMETRELİ)
 * Geniş kapsamlı parametreler (:postId) en sonda olmalıdır.
 * ---------------------------------------------------------------------------
 */

// Sadece Postun Yorumlarını Getir (Pagination Destekli)
// GET /api/posts/:postId/replies
router.get('/:postId/replies', postController.getPostReplies);

// Post Detayı (Thread yapısı ile birlikte)
// GET /api/posts/:postId
router.get('/:postId', postController.getPostDetails);
router.get('/:postId/thread', protect, postController.getPostThread);

export default router;