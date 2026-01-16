import { Request, Response, NextFunction } from 'express';
import Notification from '../models/Notification';
import User, { INotificationSettings } from '../models/User'; // Interface'i import ettik
import { notificationService } from '../services/notificationService';
import { AppError } from '../utils/appError';

/**
 * 1. BİLDİRİMLERİ GETİR
 * GET /api/notifications
 */
export const getNotifications = async (req: Request, res: Response, next: NextFunction) => {
  try {
    const page = parseInt(req.query.page as string) || 1;
    const limit = 20;
    const skip = (page - 1) * limit;

    const notifications = await Notification.find({ recipient: req.user!._id })
      .sort({ createdAt: -1 })
      .skip(skip)
      .limit(limit)
      .populate('sender', 'username firstName lastName profileImage isVerified')
      .populate('post', 'text attachments') // Postun ufak önizlemesi
      .lean();

    // Okunmamış sayısı
    const unreadCount = await Notification.countDocuments({ 
      recipient: req.user!._id, 
      isRead: false 
    });

    res.status(200).json({ 
      success: true, 
      count: notifications.length, 
      unreadCount,
      data: notifications 
    });
  } catch (error) {
    next(error);
  }
};

/**
 * 2. TEK BİLDİRİMİ OKUNDU YAP
 * PATCH /api/notifications/:id/read
 */
export const markAsRead = async (req: Request, res: Response, next: NextFunction) => {
  try {
    const { id } = req.params;
    await Notification.findOneAndUpdate(
      { _id: id, recipient: req.user!._id },
      { isRead: true }
    );
    res.status(200).json({ success: true, message: 'Marked as read' });
  } catch (error) {
    next(error);
  }
};

/**
 * 3. TÜMÜNÜ OKUNDU YAP
 * PATCH /api/notifications/read-all
 */
export const markAllAsRead = async (req: Request, res: Response, next: NextFunction) => {
  try {
    await notificationService.markAllAsRead(req.user!._id.toString());
    res.status(200).json({ success: true, message: 'All notifications marked as read' });
  } catch (error) {
    next(error);
  }
};

/**
 * 4. BİLDİRİM AYARLARINI GETİR
 * GET /api/notifications/settings
 */
export const getNotificationSettings = async (req: Request, res: Response, next: NextFunction) => {
  try {
    const user = await User.findById(req.user!._id).select('notificationSettings');
    if (!user) throw new AppError('User not found', 404);

    res.status(200).json({ 
      success: true, 
      data: user.notificationSettings 
    });
  } catch (error) {
    next(error);
  }
};

/**
 * 5. BİLDİRİM AYARLARINI GÜNCELLE
 * PATCH /api/notifications/settings
 * Body: { likes: false, pushEnabled: true ... } (Kısmi güncelleme)
 */
export const updateNotificationSettings = async (req: Request, res: Response, next: NextFunction) => {
  try {
    const updates = req.body;
    const userId = req.user!._id;

    // İzin verilen alanlar listesi (Güvenlik için)
    const allowedKeys: (keyof INotificationSettings)[] = [
      'pushEnabled', 'emailEnabled', 
      'likes', 'comments', 'follows', 
      'followRequests', 'reposts', 'mentions', 'system'
    ];

    const updateQuery: any = {};

    // Sadece geçerli boolean değerleri alıp MongoDB dot notation'a çeviriyoruz
    Object.keys(updates).forEach(key => {
      if (allowedKeys.includes(key as any) && typeof updates[key] === 'boolean') {
        updateQuery[`notificationSettings.${key}`] = updates[key];
      }
    });

    if (Object.keys(updateQuery).length === 0) {
      return res.status(400).json({ success: false, message: 'No valid settings provided' });
    }

    const updatedUser = await User.findByIdAndUpdate(
      userId,
      { $set: updateQuery },
      { new: true, runValidators: true }
    ).select('notificationSettings');

    res.status(200).json({ 
      success: true, 
      message: 'Settings updated',
      data: updatedUser?.notificationSettings 
    });
  } catch (error) {
    next(error);
  }
};