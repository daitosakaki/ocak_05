import mongoose, { Schema, Document } from 'mongoose';

export interface IPostView extends Document {
  user: mongoose.Types.ObjectId;
  post: mongoose.Types.ObjectId;
  source?: string;
  duration?: number; 
  createdAt: Date;
}

const PostViewSchema: Schema = new Schema({
  user: { type: Schema.Types.ObjectId, ref: 'User', required: true },
  post: { type: Schema.Types.ObjectId, ref: 'Post', required: true, index: true },
  
  source: String,
  duration: { type: Number, default: 0 },
  
  createdAt: { type: Date, default: Date.now }
});

// --- KRİTİK DEĞİŞİKLİK ---
// Kullanıcı ID + Post ID kombinasyonu EŞSİZ (Unique) olmalı.
// Bu sayede aynı kullanıcı aynı post için ikinci bir view kaydı oluşturamaz.
PostViewSchema.index({ user: 1, post: 1 }, { unique: true });

export default mongoose.model<IPostView>('PostView', PostViewSchema);