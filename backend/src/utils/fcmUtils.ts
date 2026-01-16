import admin from 'firebase-admin';
import User from '../models/User';
import logger from './logger';

interface PushNotificationParams {
  userId: string;
  title: string;
  body: string;
  data?: any;
}

export const sendPushNotification = async ({ userId, title, body, data }: PushNotificationParams) => {
  try {
    const user = await User.findById(userId).select('fcmTokens');
    if (!user || !user.fcmTokens || user.fcmTokens.length === 0) return;

    const tokens = user.fcmTokens.map(t => t.token).filter(t => t);
    if (tokens.length === 0) return;

    // Multicast mesaj gönderimi
    const response = await admin.messaging().sendEachForMulticast({
      tokens: tokens,
      notification: { title, body },
      data: {
        click_action: 'FLUTTER_NOTIFICATION_CLICK',
        ...data
      },
      android: { priority: 'high' },
      apns: { payload: { aps: { sound: 'default', badge: 1 } } },
    });

    // --- DETAYLANDIRILMIŞ TOKEN TEMİZLİĞİ ---
    if (response.failureCount > 0) {
      const failedTokens: string[] = [];
      
      response.responses.forEach((resp, idx) => {
        if (!resp.success && resp.error) {
          // Hata koduna bakıyoruz
          const errorCode = resp.error.code;
          
          // Şu durumlarda token artık geçersizdir:
          // 1. messaging/registration-token-not-registered (Uygulama silinmiş veya token değişmiş)
          // 2. messaging/invalid-argument (Token formatı bozuk)
          if (errorCode === 'messaging/registration-token-not-registered' || 
              errorCode === 'messaging/invalid-argument') {
            failedTokens.push(tokens[idx]);
          }
        }
      });

      if (failedTokens.length > 0) {
        logger.info(`${failedTokens.length} adet geçersiz token temizleniyor...`);
        // Veritabanından bu tokenları siliyoruz ($pull operatörü ile)
        await User.updateOne(
          { _id: userId },
          { $pull: { fcmTokens: { token: { $in: failedTokens } } } }
        );
      }
    }
    // ----------------------------------------

  } catch (error) {
    logger.error(`FCM Hatası: ${error}`);
  }
};