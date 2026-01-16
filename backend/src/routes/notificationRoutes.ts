import express from 'express';
import { protect } from '../middlewares/authMiddleware';
import * as notificationController from '../controllers/notificationController';

const router = express.Router();

router.use(protect); // Tüm rotalar giriş yapmış kullanıcı ister

// Ayarlar Rotaları (Çakışmaması için statik rotalar ID'li rotalardan önce gelmeli)
router.get('/settings', notificationController.getNotificationSettings);
router.patch('/settings', notificationController.updateNotificationSettings);

// İşlem Rotaları
router.get('/', notificationController.getNotifications);
router.patch('/read-all', notificationController.markAllAsRead);
router.patch('/:id/read', notificationController.markAsRead);

export default router;