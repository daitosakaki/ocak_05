import mongoose, { Schema, Document } from 'mongoose';

// 1. Interface Tanımı
export interface IMessage extends Document {
  conversationId: mongoose.Types.ObjectId;
  senderId: mongoose.Types.ObjectId;
  type: 'text' | 'image' | 'video' | 'audio' | 'file' | 'location' | 'sticker' | 'system';
  content?: string;
  deliveryStatus: {
    user: mongoose.Types.ObjectId;
    deliveredAt?: Date;
    readAt?: Date;
  }[];
  attachments: {
    url: string;
    publicId?: string;
    mimeType?: string;
    fileName?: string;
    size?: number;
    duration?: number;
    thumbnailUrl?: string;
  }[];
  replyTo?: mongoose.Types.ObjectId;
  isForwarded: boolean;
  status: 'sent' | 'delivered' | 'read';

  isDeleted: boolean;
  deletedAt?: Date;

  createdAt: Date;
  updatedAt: Date;
}

// 2. Schema Tanımı
const messageSchema = new Schema<IMessage>({
  conversationId: { type: Schema.Types.ObjectId, ref: 'Conversation', required: true, index: true },
  senderId: { type: Schema.Types.ObjectId, ref: 'User', required: true },
  type: {
    type: String,
    enum: ['text', 'image', 'video', 'audio', 'file', 'location', 'sticker', 'system'],
    default: 'text'
  },
  content: { type: String, trim: true },
  deliveryStatus: [{
    _id: false,
    user: { type: Schema.Types.ObjectId, ref: 'User' },
    deliveredAt: { type: Date },
    readAt: { type: Date }
  }],
  attachments: [{
    _id: false,
    url: String,
    publicId: String,
    mimeType: String,
    fileName: String,
    size: Number,
    duration: Number,
    thumbnailUrl: String
  }],
  replyTo: { type: Schema.Types.ObjectId, ref: 'Message', default: null },
  isForwarded: { type: Boolean, default: false },
  status: {
    type: String,
    enum: ['sent', 'delivered', 'read'],
    default: 'sent'
  },

  isDeleted: { type: Boolean, default: false },
  deletedAt: { type: Date, required: false }

}, {
  timestamps: true
});

// Indexler
messageSchema.index({ conversationId: 1, createdAt: -1 });

export const Message = mongoose.model<IMessage>('Message', messageSchema);