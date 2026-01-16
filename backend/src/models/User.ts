import mongoose, { Schema, Document } from 'mongoose';

// --- ARAYÜZLER (Interfaces) ---

interface IDeviceToken {
  token: string;
  platform: 'ios' | 'android' | 'web';
  lastActiveAt: Date;
}

// Detaylı Abonelik Bilgisi (RevenueCat/Store Verileri)
interface ISubscription {
  revenueCatId?: string;
  originalTransactionId?: string;
  planId: string; // 'free', 'premium_monthly', 'premium_yearly'
  status: 'active' | 'expired' | 'grace_period' | 'revoked';
  provider: 'revenuecat' | 'apple' | 'google' | 'manual';
  startDate?: Date;
  expiresAt?: Date;
  lastRenewalDate?: Date;
  autoRenew: boolean;
}

interface ISubscriptionLog {
  periodId: string;
  planId: string;
  provider: 'revenuecat' | 'apple' | 'google';
  status: 'active' | 'expired' | 'refunded';
  startDate: Date;
  endDate?: Date;
  price?: number;
  currency?: string;
}

// Detaylı Bildirim Ayarları
export interface INotificationSettings {
  // Ana Anahtarlar (Master Switches)
  pushEnabled: boolean;
  emailEnabled: boolean;
  messages: boolean;
  // Detaylı Kontroller
  likes: boolean;
  comments: boolean;
  follows: boolean;
  followRequests: boolean;
  reposts: boolean;
  mentions: boolean;
  system: boolean;
}

// Ana Kullanıcı Arayüzü
export interface IUser extends Document {
  firebaseUid: string;
  email: string;
  username: string;
  publicKey?: string;

  // Profil
  firstName: string;
  lastName?: string;
  fullName: string; // Virtual
  bio?: string;
  website?: string;
  profileImage?: string;
  headerImage?: string;
  phone?: {
    number: string;
    isVerified: boolean;
  };

  // Durumlar
  isVerified: boolean;
  isPremium: boolean;
  isActive: boolean;
  isOnboarded: boolean;

  // Ayarlar & Bildirimler
  notificationSettings: INotificationSettings; // Optimum erişim için root level'a alındı

  // Abonelik Sistemi (Geri Eklendi)
  subscription: ISubscription;
  subscriptionHistory?: ISubscriptionLog[];

  // İstatistikler
  stats: {
    postsCount: number;
    followersCount: number;
    followingCount: number;
    photosCount: number;
    videosCount: number;
    likesCount: number;
    bookmarksCount: number;
  };

  // İlişkiler & Sistem
  blockedUsers: mongoose.Types.ObjectId[];
  fcmTokens: IDeviceToken[];
  settings: {
    isPrivateAccount: boolean;
    allowTagging: boolean;
    language: string;
    theme: 'light' | 'dark' | 'system';
  };

  createdAt: Date;
  updatedAt: Date;
  lastActiveAt: Date;
}

const UserSchema = new Schema<IUser>(
  {
    firebaseUid: {
      type: String,
      required: true,
      unique: true,
      index: true,
    },
    email: {
      type: String,
      required: true,
      unique: true,
      lowercase: true,
      trim: true,
    },
    username: {
      type: String,
      required: true,
      unique: true,
      trim: true,
      lowercase: true,
      minlength: 3,
      maxlength: 30,
      index: true,
    },
    publicKey: { type: String },

    // Profil Bilgileri
    firstName: { type: String, required: true, trim: true, maxlength: 50 },
    lastName: { type: String, trim: true, maxlength: 50 },
    bio: { type: String, maxlength: 160 },
    website: { type: String, trim: true },
    profileImage: { type: String },
    headerImage: { type: String },
    phone: {
      number: String,
      isVerified: { type: Boolean, default: false },
    },

    // Durum Flagleri
    isVerified: { type: Boolean, default: false },
    isPremium: { type: Boolean, default: false, index: true }, // Hızlı kontrol için indexli
    isActive: { type: Boolean, default: true },
    isOnboarded: { type: Boolean, default: false },

    // --- BİLDİRİM AYARLARI (Optimum Yapı) ---
    notificationSettings: {
      pushEnabled: { type: Boolean, default: true },
      emailEnabled: { type: Boolean, default: true },
      messages: { type: Boolean, default: true },
      likes: { type: Boolean, default: true },
      comments: { type: Boolean, default: true },
      follows: { type: Boolean, default: true },
      followRequests: { type: Boolean, default: true },
      reposts: { type: Boolean, default: true },
      mentions: { type: Boolean, default: true },
      system: { type: Boolean, default: true },
    },

    // --- ABONELİK SİSTEMİ (Detaylı) ---
    subscription: {
      revenueCatId: { type: String, index: true }, // Webhook eşleşmesi için index
      originalTransactionId: String,
      planId: { type: String, default: 'free' },
      status: {
        type: String,
        enum: ['active', 'expired', 'grace_period', 'revoked'],
        default: 'expired'
      },
      provider: { type: String, default: 'revenuecat' },
      startDate: Date,
      expiresAt: { type: Date, index: 1 }, // Cron job ile süresi bitenleri bulmak için index
      lastRenewalDate: Date,
      autoRenew: { type: Boolean, default: false }
    },

    // İstatistikler
    stats: {
      postsCount: { type: Number, default: 0 },
      followersCount: { type: Number, default: 0 },
      followingCount: { type: Number, default: 0 },
      photosCount: { type: Number, default: 0 },
      videosCount: { type: Number, default: 0 },
      likesCount: { type: Number, default: 0 },
      bookmarksCount: { type: Number, default: 0 },
    },

    // Genel Ayarlar
    settings: {
      isPrivateAccount: { type: Boolean, default: false },
      allowTagging: { type: Boolean, default: true },
      language: { type: String, default: 'tr' },
      theme: { type: String, enum: ['light', 'dark', 'system'], default: 'system' },
    },

    // FCM Tokenları
    fcmTokens: [
      {
        token: { type: String, required: true },
        platform: { type: String, enum: ['ios', 'android', 'web'], required: true },
        lastActiveAt: { type: Date, default: Date.now },
      },
    ],

    // Geçmiş (Varsayılan sorgularda gelmez)
    subscriptionHistory: {
      type: [{
        _id: false,
        periodId: String,
        planId: String,
        provider: String,
        status: String,
        startDate: Date,
        endDate: Date,
        price: Number
      }],
      select: false
    },

    blockedUsers: [{ type: Schema.Types.ObjectId, ref: 'User' }],
    lastActiveAt: { type: Date, default: Date.now, index: -1 }
  },
  {
    timestamps: true,
    toJSON: { virtuals: true },
    toObject: { virtuals: true }
  }
);

// --- INDEXLER ---
UserSchema.index({ _id: 1, username: 1 });
UserSchema.index({ lastActiveAt: -1, isActive: 1 });
UserSchema.index({ 'settings.isPrivateAccount': 1 });
// Abonelik süresi dolanları bulmak için önemli index
UserSchema.index({ 'subscription.expiresAt': 1, 'subscription.autoRenew': 1 });

UserSchema.virtual('fullName').get(function () {
  return this.lastName ? `${this.firstName} ${this.lastName}` : this.firstName;
});

// Güvenlik: Hassas verileri JSON çıktısından temizle
UserSchema.methods.toJSON = function () {
  const obj = this.toObject();
  delete obj.fcmTokens;
  delete obj.firebaseUid;
  delete obj.subscriptionHistory;
  delete obj.__v;
  return obj;
};

export default mongoose.model<IUser>('User', UserSchema);