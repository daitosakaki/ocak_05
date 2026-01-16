import Notification, { NotificationType } from '../models/Notification';
import User from '../models/User';
import { sendPushNotification } from '../utils/fcmUtils';
import logger from '../utils/logger';

export const notificationService = {

  /**
   * GENEL BİLDİRİM GÖNDER (DB Kayıt + Push)
   */
  sendNotification: async (
    recipientId: string,
    senderId: string,
    type: NotificationType,
    resourceId?: string,
    customMessage?: string
  ) => {
    // Fire-and-forget: Ana akışı bloklamamak için try-catch bloğunu promise zinciri gibi yönetebiliriz 
    // veya await kullanmadan çağırabiliriz. Ancak güvenli olması için burada async bırakıyoruz.
    try {
      if (recipientId.toString() === senderId.toString() && type !== 'system') return;

      const recipient = await User.findById(recipientId)
        .select('notificationSettings fcmTokens username firstName lastName');
      
      if (!recipient) return;

      // 1. AYAR KONTROLÜ
      const settings = recipient.notificationSettings as any;
      
      // Type ile settings key'i eşleştiren basit bir map
      const typeKeyMap: Record<string, string> = {
        like: 'likes',
        comment: 'comments',
        reply: 'comments',
        follow: 'follows',
        follow_request: 'followRequests',
        follow_accept: 'follows',
        repost: 'reposts',
        mention: 'mentions',
        system: 'system'
      };

      const settingKey = typeKeyMap[type];
      if (settingKey && settings[settingKey] === false) {
        return; // Kullanıcı bu bildirimi kapatmış
      }

      // 2. DB KAYIT (Uygulama içi bildirimler)
      await Notification.create({
        recipient: recipientId,
        sender: senderId,
        type,
        post: ['like', 'comment', 'reply', 'repost', 'mention'].includes(type) ? resourceId : undefined,
        message: customMessage
      });

      // 3. PUSH BİLDİRİMİ
      if (!settings.pushEnabled) return;

      const sender = await User.findById(senderId).select('username firstName lastName');
      const senderName = sender 
        ? (sender.firstName ? `${sender.firstName} ${sender.lastName || ''}` : sender.username) 
        : 'Birisi';

      const { title, body } = generateNotificationText(type, senderName, customMessage);

      await sendPushNotification({
        userId: recipientId,
        title,
        body,
        data: {
          type,
          resourceId: resourceId || '',
          senderId,
          click_action: 'FLUTTER_NOTIFICATION_CLICK'
        }
      });

    } catch (error) {
      logger.error(`Notification failed for user ${recipientId}:`, error);
    }
  },

  /**
   * SOHBET BİLDİRİMİ (Özelleştirilmiş + Yüksek Performans)
   * chatController'daki lojiği buraya aldık ve optimize ettik.
   */
  sendChatNotification: async (conversation: any, message: any, senderId: string, senderUser: any) => {
    try {
      // 1. Alıcıları Filtrele (Gönderen hariç)
      const recipientIds = conversation.participants
        .filter((p: any) => p.user.toString() !== senderId)
        .map((p: any) => p.user.toString());

      if (recipientIds.length === 0) return;

      // 2. Tüm alıcıları tek sorguda çek
      const recipients = await User.find({ _id: { $in: recipientIds } })
        .select('notificationSettings fcmTokens username');

      const senderName = senderUser.firstName 
        ? `${senderUser.firstName} ${senderUser.lastName || ''}` 
        : senderUser.username;

      // Mesaj içeriğini hazırla
      let bodyText = message.content;
      if (message.type === 'image') bodyText = '📷 Bir fotoğraf gönderdi';
      else if (message.type === 'video') bodyText = '🎥 Bir video gönderdi';
      else if (message.type === 'audio') bodyText = '🎤 Bir ses gönderdi';

      const title = conversation.isGroup ? conversation.groupName : senderName;
      const body = conversation.isGroup ? `${senderName}: ${bodyText}` : bodyText;

      // 3. Paralel Gönderim (Promise.all)
      // Döngü içinde await kullanmak yerine tüm promise'leri topluyoruz.
      const pushPromises = recipients.map(async (recipient) => {
        const pushEnabled = recipient.notificationSettings?.pushEnabled ?? true;
        const msgEnabled = (recipient.notificationSettings as any)?.messages ?? true;

        if (!pushEnabled || !msgEnabled) return;

        // Sessize alma kontrolü
        const participantData = conversation.participants.find(
            (p: any) => p.user.toString() === recipient._id.toString()
        );
        if (participantData && participantData.isMuted) return;

        // Push Gönder
        return sendPushNotification({
          userId: recipient._id.toString(),
          title,
          body,
          data: {
            type: 'chat_message',
            conversationId: conversation._id.toString(),
            senderId: senderId,
            click_action: 'FLUTTER_NOTIFICATION_CLICK'
          }
        });
      });

      await Promise.all(pushPromises);

    } catch (error) {
      logger.error('Chat notification error:', error);
    }
  },

  markAllAsRead: async (userId: string) => {
    await Notification.updateMany({ recipient: userId, isRead: false }, { isRead: true });
  }
};

// Yardımcı: Metin Oluşturucu
const generateNotificationText = (type: NotificationType, senderName: string, customMessage?: string) => {
  let title = 'Yeni Bildirim';
  let body = '';

  switch (type) {
    case 'like':
      title = 'Beğeni';
      body = `${senderName} gönderini beğendi.`;
      break;
    case 'comment':
      title = 'Yorum';
      body = `${senderName} gönderine yorum yaptı.`;
      break;
    case 'reply':
      title = 'Cevap';
      body = `${senderName} yorumuna cevap verdi.`;
      break;
    case 'follow':
      title = 'Yeni Takipçi';
      body = `${senderName} seni takip etmeye başladı.`;
      break;
    case 'follow_request':
      title = 'Takip İsteği';
      body = `${senderName} seni takip etmek istiyor.`;
      break;
    case 'follow_accept':
      title = 'İstek Kabulü';
      body = `${senderName} takip isteğini kabul etti.`;
      break;
    case 'repost':
      title = 'Repost';
      body = `${senderName} gönderini paylaştı.`;
      break;
    case 'mention':
      title = 'Etiket';
      body = `${senderName} bir gönderide senden bahsetti.`;
      break;
    case 'system':
      title = 'Duyuru';
      body = customMessage || 'Sistemden yeni mesaj.';
      break;
  }
  return { title, body };
};