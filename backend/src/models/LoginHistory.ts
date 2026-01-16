import mongoose, { Schema, Document } from 'mongoose';

export interface ILoginHistory extends Document {
  user: mongoose.Types.ObjectId;
  ip: string;
  userAgent: string;
  deviceInfo: Record<string, any>;
  createdAt: Date;
}

const LoginHistorySchema: Schema = new Schema({
  user: { type: Schema.Types.ObjectId, ref: 'User', required: true, index: true },
  ip: { type: String, required: true },
  userAgent: { type: String },
  deviceInfo: { type: Schema.Types.Mixed },
  createdAt: { type: Date, default: Date.now, expires: '1y' }
});

export default mongoose.model<ILoginHistory>('LoginHistory', LoginHistorySchema);