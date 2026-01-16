import { Request, Response, NextFunction } from 'express';
import mongoose from 'mongoose';
import { Message } from '../models/Message';
import { Conversation } from '../models/Conversation';
import { AppError } from '../utils/appError';
import { notificationService } from '../services/notificationService';

// Helper: User ID alma
const getUserId = (req: Request): string => (req.user as any)._id.toString();

/**
 * 1. SOHBET BAŞLAT / GETİR
 */
export const getOrCreateConversation = async (req: Request, res: Response, next: NextFunction) => {
  try {
    const { targetUserId } = req.body;
    const currentUserId = getUserId(req);

    if (targetUserId === currentUserId) {
      throw new AppError('Cannot start conversation with yourself', 400);
    }

    // Var olan sohbeti ara
    let conversation = await Conversation.findOne({
      isGroup: false,
      'participants.user': { $all: [currentUserId, targetUserId] }
    })
      .populate('participants.user', 'username firstName lastName profileImage isVerified publicKey')
      .populate('lastMessage.sender', 'username');

    if (!conversation) {
      // Yoksa yeni oluştur
      conversation = await Conversation.create({
        participants: [
          { user: currentUserId, unreadCount: 0 },
          { user: targetUserId, unreadCount: 0 }
        ],
        isGroup: false,
        creator: currentUserId
      });

      // Populate edip dön
      conversation = await Conversation.findById(conversation._id)
        .populate('participants.user', 'username firstName lastName profileImage isVerified publicKey') as any;
    }

    res.status(200).json({ success: true, data: conversation });
  } catch (error) {
    next(error);
  }
};

/**
 * 2. MESAJ GÖNDER
 */
export const sendMessage = async (req: Request, res: Response, next: NextFunction) => {
  const session = await mongoose.startSession();
  session.startTransaction();

  try {
    const { conversationId, content, type = 'text', mediaUrl, attachments } = req.body;
    const senderId = getUserId(req);

    // 1. Sohbeti kontrol et
    const conversation = await Conversation.findById(conversationId).session(session);
    if (!conversation) throw new AppError('Conversation not found', 404);

    const isParticipant = conversation.participants.some(p => p.user.toString() === senderId);
    if (!isParticipant) throw new AppError('You are not a participant', 403);

    // Attachment hazırlığı (Hem mediaUrl hem de attachments array'ini destekleyelim)
    let msgAttachments: any[] = [];

    if (mediaUrl) {
      msgAttachments.push({
        url: mediaUrl,
        mimeType: type === 'image' ? 'image/jpeg' : (type === 'video' ? 'video/mp4' : undefined),
        fileName: 'media'
      });
    }

    if (attachments && Array.isArray(attachments)) {
      msgAttachments = [...msgAttachments, ...attachments];
    }

    // Mesaj içeriğini belirle
    let messageContent = content;
    if (type !== 'text' && !content) {
      messageContent = type === 'image' ? '📷 Fotoğraf' : (type === 'video' ? '🎥 Video' : '📎 Dosya');
    }

    // 2. Mesajı oluştur (MODEL UYUMLULUĞU DÜZELTİLDİ)
    const newMessage = await Message.create([{
      conversationId,
      senderId: new mongoose.Types.ObjectId(senderId),
      content: messageContent,
      attachments: msgAttachments,
      type,
      // HATA DÜZELTİLDİ: readBy yerine deliveryStatus kullanılıyor
      deliveryStatus: [{
        user: new mongoose.Types.ObjectId(senderId),
        readAt: new Date(),
        deliveredAt: new Date()
      }]
    }], { session });

    // 3. Sohbeti güncelle (Son mesaj ve okunmamış sayısı)
    conversation.participants.forEach(p => {
      if (p.user.toString() !== senderId) {
        p.unreadCount += 1;
      }
    });

    conversation.lastMessage = {
      _id: newMessage[0]._id as mongoose.Types.ObjectId,
      content: messageContent,
      sender: new mongoose.Types.ObjectId(senderId),
      type,
      createdAt: new Date()
    };

    await conversation.save({ session });
    await session.commitTransaction();

    // 4. Bildirim Gönder (Transaction bittikten sonra)
    notificationService.sendChatNotification(conversation, newMessage[0], senderId, req.user)
      .catch(err => console.error('Background notification error:', err));

    res.status(201).json({ success: true, data: newMessage[0] });
  } catch (error) {
    await session.abortTransaction();
    next(error);
  } finally {
    session.endSession();
  }
};

/**
 * 3. MESAJLARI GETİR
 */
export const getMessages = async (req: Request, res: Response, next: NextFunction) => {
  try {
    const { conversationId } = req.params;
    const page = parseInt(req.query.page as string) || 1;
    const limit = 30;
    const skip = (page - 1) * limit;

    const messages = await Message.find({ conversationId })
      .sort({ createdAt: -1 })
      .skip(skip)
      .limit(limit)
      .populate('senderId', 'username profileImage')
      .lean();

    res.status(200).json({ success: true, count: messages.length, data: messages.reverse() });
  } catch (error) {
    next(error);
  }
};

/**
 * 4. SOHBET LİSTESİ
 */
export const getMyConversations = async (req: Request, res: Response, next: NextFunction) => {
  try {
    const userId = getUserId(req);

    const conversations = await Conversation.find({
      'participants.user': userId,
      'participants.isArchived': false
    })
      .populate('participants.user', 'username firstName lastName profileImage isVerified publicKey')
      .sort({ updatedAt: -1 })
      .lean();

    res.status(200).json({ success: true, count: conversations.length, data: conversations });
  } catch (error) {
    next(error);
  }
};

/**
 * 5. OKUNDU İŞARETLE
 */
export const markAsRead = async (req: Request, res: Response, next: NextFunction) => {
  try {
    const { conversationId } = req.body;
    const userId = getUserId(req);

    // Sohbet sayacını sıfırla
    await Conversation.updateOne(
      { _id: conversationId, 'participants.user': userId },
      { $set: { 'participants.$.unreadCount': 0 } }
    );

    // HATA DÜZELTİLDİ: readBy yerine deliveryStatus kullanılıyor
    // Eğer kullanıcı daha önce bu mesajın deliveryStatus listesinde YOKSA ekle.
    await Message.updateMany(
      {
        conversationId,
        'deliveryStatus.user': { $ne: userId } // Henüz listelenmemişse
      },
      {
        $push: {
          deliveryStatus: {
            user: userId,
            readAt: new Date(),
            deliveredAt: new Date() // Okunduğunda teslim edilmiş de sayılır
          }
        }
      }
    );

    res.status(200).json({ success: true, message: 'Marked as read' });
  } catch (error) {
    next(error);
  }
};