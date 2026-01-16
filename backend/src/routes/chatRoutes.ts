import express from 'express';
import { protect } from '../middlewares/authMiddleware';
import * as chatController from '../controllers/chatController';
import { validate } from '../middlewares/validationMiddleware';
import {
  getOrCreateConversationSchema,
  sendMessageSchema,
  markAsReadSchema,
} from '../validations/chatValidation';

const router = express.Router();

// Tüm rotalar için oturum açma zorunluluğu
router.use(protect);

// --- SOHBET YÖNETİMİ ---

/**
 * @route   POST /api/chat
 * @desc    Yeni sohbet başlatır veya var olanı döner
 * @body    { targetUserId: string }
 */
router.post(
  '/',
  validate(getOrCreateConversationSchema),
  chatController.getOrCreateConversation
);

/**
 * @route   GET /api/chat
 * @desc    Kullanıcının sohbet listesini (Inbox) getirir
 */
router.get(
  '/',
  chatController.getMyConversations
);

// --- MESAJLAŞMA ---

/**
 * @route   POST /api/chat/message
 * @desc    Mesaj gönderir
 * @body    { conversationId, content, type, ... }
 */
router.post(
  '/message',
  validate(sendMessageSchema),
  chatController.sendMessage
);

/**
 * @route   GET /api/chat/:conversationId/messages
 * @desc    Bir sohbetin mesaj geçmişini getirir
 * @query   ?page=1&limit=30
 */
router.get(
  '/:conversationId/messages',
  chatController.getMessages
);

/**
 * @route   PATCH /api/chat/read
 * @desc    Mesajları okundu olarak işaretler
 * @body    { conversationId: string }
 */
router.patch(
  '/read',
  validate(markAsReadSchema),
  chatController.markAsRead
);

export default router;