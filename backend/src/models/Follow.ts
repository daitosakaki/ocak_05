import mongoose, { Schema, Document } from 'mongoose';

export interface IFollow extends Document {
  follower: mongoose.Types.ObjectId;  // Takip eden
  following: mongoose.Types.ObjectId; // Takip edilen
  status: 'pending' | 'accepted' | 'rejected';
  createdAt: Date;
  acceptedAt?: Date;
}

const FollowSchema: Schema = new Schema({
  follower: { 
    type: Schema.Types.ObjectId, 
    ref: 'User', 
    required: true, 
    index: true 
  },
  following: { 
    type: Schema.Types.ObjectId, 
    ref: 'User', 
    required: true, 
    index: true 
  },
  status: { 
    type: String, 
    enum: ['pending', 'accepted', 'rejected'], 
    default: 'accepted',
    index: true
  },
  acceptedAt: { 
    type: Date 
  }
}, { timestamps: true });

// KRİTİK İNDEXLER - Performans için zorunlu
FollowSchema.index({ follower: 1, following: 1 }, { unique: true }); // Duplicate takip önleme
FollowSchema.index({ following: 1, status: 1 }); // Takipçi listesi için
FollowSchema.index({ follower: 1, status: 1 });  // Takip edilen listesi için
FollowSchema.index({ following: 1, status: 1, createdAt: -1 }); // Sıralı takipçi listesi

// Sharding için önerilen shard key
// sh.shardCollection("app.follows", { follower: 1, following: 1 })

export default mongoose.model<IFollow>('Follow', FollowSchema);