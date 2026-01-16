import mongoose, { Schema, Document } from 'mongoose';

export interface IReport extends Document {
  reporter: mongoose.Types.ObjectId; // Şikayet eden
  
  // Şikayet Edilen Nesne (Post veya User)
  targetId: mongoose.Types.ObjectId;
  targetModel: 'Post' | 'User';

  reason: string; // Spam, Nudity, Harassment vb.
  description?: string; // Kullanıcının eklediği not
  
  status: 'pending' | 'resolved' | 'rejected'; // Admin inceleme durumu
  createdAt: Date;
}

const ReportSchema: Schema = new Schema({
  reporter: { type: Schema.Types.ObjectId, ref: 'User', required: true },
  
  targetId: { type: Schema.Types.ObjectId, required: true, refPath: 'targetModel' },
  targetModel: { type: String, required: true, enum: ['Post', 'User'] },

  reason: { 
    type: String, 
    required: true, 
    enum: [
        'spam', 
        'inappropriate_content', // Uygunsuz içerik
        'harassment',            // Taciz
        'hate_speech',           // Nefret söylemi
        'violence',              // Şiddet
        'fake_news',             // Yanıltıcı bilgi
        'other'
    ] 
  },
  
  description: { type: String, maxlength: 500 }, // Opsiyonel açıklama

  status: { 
    type: String, 
    enum: ['pending', 'resolved', 'rejected'], 
    default: 'pending',
    index: true 
  }
}, { timestamps: true });

// Bir kullanıcı aynı içeriği defalarca şikayet edemesin
ReportSchema.index({ reporter: 1, targetId: 1 }, { unique: true });

export default mongoose.model<IReport>('Report', ReportSchema);