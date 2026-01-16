import mongoose, { Schema, Document } from 'mongoose';

// Bildirim Tipleri
export type NotificationType = 
  | 'like' 
  | 'comment' 
  | 'reply' 
  | 'follow' 
  | 'follow_request' 
  | 'follow_accept' 
  | 'repost' 
  | 'mention'
  | 'system';

export interface INotification extends Document {
  recipient: mongoose.Types.ObjectId;
  sender: mongoose.Types.ObjectId;
  type: NotificationType;
  post?: mongoose.Types.ObjectId; // İlgili post
  commentId?: mongoose.Types.ObjectId; // İlgili yorum
  message?: string; // Özelleştirilmiş mesaj (özellikle sistem mesajları için)
  isRead: boolean;
  createdAt: Date;
}

const notificationSchema = new Schema<INotification>(
  {
    recipient: {
      type: Schema.Types.ObjectId,
      ref: 'User',
      required: true,
      index: true,
    },
    sender: {
      type: Schema.Types.ObjectId,
      ref: 'User',
      required: true,
    },
    type: {
      type: String,
      enum: [
        'like', 
        'comment', 
        'reply', 
        'follow', 
        'follow_request', 
        'follow_accept', 
        'repost', 
        'mention',
        'system'
      ],
      required: true,
    },
    post: {
      type: Schema.Types.ObjectId,
      ref: 'Post',
    },
    commentId: {
      type: Schema.Types.ObjectId,
    },
    message: {
      type: String,
    },
    isRead: {
      type: Boolean,
      default: false,
    },
  },
  {
    timestamps: true,
  }
);

// 1. En sık kullanılan sorgu: "Benim bildirimlerim, tarihe göre sıralı"
notificationSchema.index({ recipient: 1, createdAt: -1 });

// 2. Okunmamış bildirim sayısı sorgusu için:
notificationSchema.index({ recipient: 1, isRead: 1 });

export default mongoose.model<INotification>('Notification', notificationSchema);