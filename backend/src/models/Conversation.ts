import mongoose, { Schema, Document } from 'mongoose';

export interface IParticipant {
  user: mongoose.Types.ObjectId;
  unreadCount: number;
  lastSeenAt: Date;
  isMuted: boolean;
  isPinned: boolean;
  isArchived: boolean;
}

export interface IConversation extends Document {
  participants: IParticipant[];
  isGroup: boolean;
  groupName?: string;
  groupPhoto?: string;
  groupAdmins?: mongoose.Types.ObjectId[];
  groupDescription?: string;
  lastMessage?: {
    _id: mongoose.Types.ObjectId;
    content: string;
    sender: mongoose.Types.ObjectId;
    type: string;
    createdAt: Date;
  };
  creator?: mongoose.Types.ObjectId;
  createdAt: Date;
  updatedAt: Date;
}

const conversationSchema = new Schema<IConversation>({
  participants: [{
    _id: false,
    user: { type: Schema.Types.ObjectId, ref: 'User', required: true },
    unreadCount: { type: Number, default: 0 },
    lastSeenAt: { type: Date, default: Date.now },
    isMuted: { type: Boolean, default: false },
    isPinned: { type: Boolean, default: false },
    isArchived: { type: Boolean, default: false }
  }],
  isGroup: { type: Boolean, default: false },
  groupName: { type: String, trim: true },
  groupPhoto: { type: String, default: "default_group.png" },
  groupAdmins: [{ type: Schema.Types.ObjectId, ref: 'User' }],
  groupDescription: { type: String, maxlength: 500 },
  
  lastMessage: {
    _id: { type: Schema.Types.ObjectId, ref: 'Message' },
    content: { type: String },
    sender: { type: Schema.Types.ObjectId, ref: 'User' },
    type: { type: String },
    createdAt: { type: Date }
  },
  creator: { type: Schema.Types.ObjectId, ref: 'User' }
}, {
  timestamps: true
});

conversationSchema.index({ "participants.user": 1, updatedAt: -1 });
conversationSchema.index({ "participants.user": 1, "participants.unreadCount": 1 });

// Named export olarak dışarı açıyoruz
export const Conversation = mongoose.model<IConversation>('Conversation', conversationSchema);