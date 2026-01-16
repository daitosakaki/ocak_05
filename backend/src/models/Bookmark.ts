import mongoose, { Schema, Document } from 'mongoose';

export interface IBookmark extends Document {
  user: mongoose.Types.ObjectId;
  post: mongoose.Types.ObjectId;
  createdAt: Date;
}

const BookmarkSchema: Schema = new Schema({
  user: { 
    type: Schema.Types.ObjectId, 
    ref: 'User', 
    required: true, 
    index: true 
  },
  post: { 
    type: Schema.Types.ObjectId, 
    ref: 'Post', 
    required: true, 
    index: true 
  }
}, { timestamps: { createdAt: true, updatedAt: false } }); // Sadece createdAt yeterli

// İNDEXLER
// 1. Bir kullanıcı bir postu sadece bir kez kaydedebilir (Unique)
BookmarkSchema.index({ user: 1, post: 1 }, { unique: true });

// 2. Kullanıcının kaydettiklerini tarihe göre tersten (en yeni) çekmek için
BookmarkSchema.index({ user: 1, createdAt: -1 });

export default mongoose.model<IBookmark>('Bookmark', BookmarkSchema);