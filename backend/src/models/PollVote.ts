import mongoose, { Schema, Document } from 'mongoose';

export interface IPollVote extends Document {
  post: mongoose.Types.ObjectId;    // Hangi posttaki anket?
  user: mongoose.Types.ObjectId;    // Kim oy verdi?
  optionId: string;                 // Hangi şıkka oy verdi? (Post.attachments.pollOptions.id ile eşleşir)
  createdAt: Date;
}

const PollVoteSchema: Schema = new Schema({
  post: { type: Schema.Types.ObjectId, ref: 'Post', required: true, index: true },
  user: { type: Schema.Types.ObjectId, ref: 'User', required: true, index: true },
  optionId: { type: String, required: true }
}, { timestamps: true });

// ÖNEMLİ: Bir kullanıcı bir posttaki ankete SADECE 1 KERE oy verebilir.
// Bu index veritabanı seviyesinde bunu garanti altına alır.
PollVoteSchema.index({ post: 1, user: 1 }, { unique: true });

export default mongoose.model<IPollVote>('PollVote', PollVoteSchema);