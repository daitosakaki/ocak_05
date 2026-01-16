import mongoose, { Schema, Document } from 'mongoose';

export interface IVote extends Document {
  user: mongoose.Types.ObjectId;
  post: mongoose.Types.ObjectId;
  type: 'like' | 'dislike';
  createdAt: Date;
}

const VoteSchema: Schema = new Schema({
  user: { type: Schema.Types.ObjectId, ref: 'User', required: true },
  post: { type: Schema.Types.ObjectId, ref: 'Post', required: true, index: true },
  type: { type: String, enum: ['like', 'dislike'], required: true },
  createdAt: { type: Date, default: Date.now }
});

// Bir kullanıcı bir gönderiye sadece 1 oy (like ya da dislike) verebilir.
VoteSchema.index({ user: 1, post: 1 }, { unique: true });

export default mongoose.model<IVote>('Vote', VoteSchema);