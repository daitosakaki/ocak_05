import LoginHistory from '../models/LoginHistory';
import User, { IUser } from '../models/User';
import { Request } from 'express';

export const loginOrRegister = async (firebaseUid: string, email: string) => {
  let user = await User.findOne({ firebaseUid });

  if (!user) {
    // Yeni Kayıt
    user = await User.create({
      firebaseUid,
      email,
      isPremium: false
    });
  } else {
    // Giriş Başarılı, belki son giriş tarihini güncellersin
  }

  return user;
};

export const syncPhone = async (userId: string, phoneNumber: string) => {
  const user = await User.findById(userId);
  if (!user) throw new Error("User not found");

  // Eğer 'phone' objesi hiç yoksa oluştur
  if (!user.phone) {
    user.phone = { number: phoneNumber, isVerified: true };
  } else {
    user.phone.number = phoneNumber;
    user.phone.isVerified = true;
  }

  await user.save();
  return user;
};

/**
 * Kullanıcı giriş geçmişini kaydeder.
 * @param userId Kullanıcı ID'si
 * @param req Express Request objesi (IP ve Headerlar için)
 * @param explicitDeviceInfo Body'den gelen cihaz bilgisi (Login endpointi için)
 */
export const recordLoginHistory = async (userId: any, req: Request, explicitDeviceInfo?: any) => {
  try {
    const ip = req.headers['x-forwarded-for']?.toString().split(',')[0] || req.ip || '0.0.0.0';
    const userAgent = req.headers['user-agent'] || 'Unknown';

    let deviceInfo = explicitDeviceInfo;

    // Header'dan geliyorsa (GetMe isteği) Parse et
    if (!deviceInfo) {
      try {
        const headerData = req.headers['x-device-info'] as string;
        if (headerData) {
          deviceInfo = JSON.parse(headerData);
        }
      } catch (e) {}
    }

    // Hala boşsa varsayılan basit bir obje ata
    if (!deviceInfo) {
      deviceInfo = { platform: 'unknown_or_web' };
    }

    // Veritabanına olduğu gibi kaydet (Schema Mixed olduğu için hata vermez)
    await LoginHistory.create({
      user: userId,
      ip: ip,
      userAgent: userAgent,
      deviceInfo: deviceInfo 
    });

  } catch (error) {
    console.error('Audit Log Error:', error);
  }
};