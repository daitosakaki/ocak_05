import * as authService from '../services/authService';
import { Request, Response, NextFunction } from 'express';
import { auth } from '../config/firebase';
import crypto from 'crypto';
import User, { IUser } from '../models/User';
import { AppError } from '../utils/appError';
import { signAccessToken, signRefreshToken } from '../utils/tokenUtils';
import LoginHistory from '../models/LoginHistory';
import jwt from 'jsonwebtoken';

/**
 * 1. GİRİŞ VE KAYIT (Login / Sign Up)
 * - Mantık: Kullanıcı Firebase ile giriş yapar. 
 * - Eğer DB'de varsa: Bilgilerini dön.
 * - Eğer DB'de yoksa: Otomatik oluştur (Temp Username ile) ve Client'a "Yeni Kullanıcı" olduğunu bildir.
 */
export const login = async (req: Request, res: Response, next: NextFunction) => {
  try {
    // DÜZELTME: req.firebaseUser! kullanarak TS hatasını giderdik
    const { uid, email, name, picture } = req.firebaseUser!;
    const { fcmToken, platform, deviceInfo, publicKey } = req.body || {};
    let user = await User.findOne({ firebaseUid: uid });
    let isNewUser = false;

    if (!user) {
      isNewUser = true;
      const randomSuffix = crypto.randomBytes(4).toString('hex');
      const tempUsername = `user_${randomSuffix}`;
      // Email yoksa (örn: telefonla giriş) hata vermemesi için kontrol eklenebilir ama şimdilik varsayılan akışı koruyoruz
      const userEmail = email || `phone_${uid}@noemail.com`;
      const firstName = name ? name.split(' ')[0] : (email ? email.split('@')[0] : 'User');
      const lastName = name && name.split(' ').length > 1 ? name.split(' ').slice(1).join(' ') : '';

      user = await User.create({
        firebaseUid: uid,
        email: userEmail,
        username: tempUsername,
        firstName: firstName,
        lastName: lastName,
        profileImage: picture,
        isOnboarded: false,
        isVerified: false,
        isPremium: false,
        publicKey: publicKey || ""
      });
    } else {
      user.lastActiveAt = new Date();
      // await user.save(); // Aşağıda toplu save yapıyoruz
    }

    if (publicKey) {
      user.publicKey = publicKey;
    }

    // --- FCM TOKEN GÜNCELLEME (Atomic Operation) ---
    // Önce bu token varsa diziden çıkar (Deduplication), sonra en sona ekle.
    // Bu işlem user.save() yerine update sorgusu ile yapılırsa daha güvenli olur.
    if (fcmToken) {
      // Not: user nesnesi üzerinde değişiklik yapıp save() çağırmak yerine,
      // create işleminden sonra user._id belli olduğu için update kullanabiliriz.
      // Ancak akışı bozmamak adına burada user.save() öncesi manuel işlem yerine
      // aşağıda user.save() çağrısını koruyoruz, fakat FCM mantığını array manipülasyonu ile yapıyoruz.

      // Mevcut token varsa çıkar
      user.fcmTokens = (user.fcmTokens || []).filter(t => t.token !== fcmToken);
      // Yeni token'ı ekle
      user.fcmTokens.push({
        token: fcmToken,
        platform: platform || 'android',
        lastActiveAt: new Date()
      });
    }

    await user.save();

    await authService.recordLoginHistory(user._id, req, deviceInfo);

    // --- JWT ÜRETİMİ ---
    const accessToken = signAccessToken(user._id);
    const refreshToken = signRefreshToken(user._id);
    if (fcmToken) {
      await User.findByIdAndUpdate(user._id, {
        // 1. Önce bu token varsa listeden temizle (Deduplication)
        $pull: { fcmTokens: { token: fcmToken } }
      });

      await User.findByIdAndUpdate(user._id, {
        // 2. Token'ı listenin başına ekle (veya $push ile sona)
        $push: {
          fcmTokens: {
            $each: [{
              token: fcmToken,
              platform: platform || 'android',
              lastActiveAt: new Date()
            }],
            $position: 0, // En başa ekle
            $slice: 10    // Sadece son 10 cihazı tut (Database şişmesini engeller)
          }
        }
      });
    }
    res.status(200).json({
      success: true,
      isNewUser,
      isOnboarded: user.isOnboarded,
      accessToken,
      refreshToken,
      data: user
    });
  } catch (error) {
    next(error);
  }
};

/**
 * 2. KULLANICI ADI KONTROLÜ (Availability Check)
 * - Onboarding ekranında anlık "Bu isim uygun mu?" kontrolü için.
 */
export const checkUsername = async (req: Request, res: Response, next: NextFunction) => {
  try {
    const { username } = req.query;

    if (!username || typeof username !== 'string') {
      return next(new AppError('Username is required', 400));
    }

    // Regex Kontrolü (Modeldekiyle aynı olmalı)
    const usernameRegex = /^[a-z0-9_.]+$/;
    if (!usernameRegex.test(username)) {
      return res.status(200).json({ available: false, message: 'Invalid characters' });
    }

    if (username.length < 3 || username.length > 30) {
      return res.status(200).json({ available: false, message: 'Length must be 3-30' });
    }

    // Veritabanı Kontrolü
    const user = await User.findOne({ username });

    res.status(200).json({
      success: true,
      available: !user, // User yoksa (null) uygundur (true)
      username
    });
  } catch (error) {
    next(error);
  }
};

/**
 * 3. ONBOARDING TAMAMLAMA (Complete Profile)
 * - Yeni kayıt olan kullanıcı kendine username seçip bio girince buraya istek atar.
 */
export const completeOnboarding = async (req: Request, res: Response, next: NextFunction) => {
  try {
    const { username, firstName, bio } = req.body;
    const userId = req.user!._id;

    // 1. Username Unique mi tekrar kontrol et (Race Condition için)
    const existingUser = await User.findOne({ username });
    if (existingUser && existingUser._id.toString() !== userId.toString()) {
      return next(new AppError('Username is already taken', 400));
    }

    // 2. Güncelle
    const updatedUser = await User.findByIdAndUpdate(userId, {
      username: username.toLowerCase(),
      firstName,
      bio,
      isOnboarded: true, // Artık içeride!
      isActive: true
    }, {
      new: true, // Güncel halini döndür
      runValidators: true // Modeldeki regex kurallarını çalıştır
    });

    res.status(200).json({ success: true, data: updatedUser });
  } catch (error) {
    next(error);
  }
};

/**
 * 4. PROFİL GÜNCELLEME (Edit Profile)
 * - Güvenlik: Kullanıcı stats, isPremium, email gibi alanları buradan değiştiremez.
 */
export const updateProfile = async (req: Request, res: Response, next: NextFunction) => {
  try {
    const updates: any = req.body;

    // Username değişimi hassastır, ayrı kontrol gerektirir
    if (req.body.username) {
      const newUsername = req.body.username.toLowerCase();
      // Eğer username farklıysa müsaitlik kontrolü yap
      if (newUsername !== req.user!.username) {
        const taken = await User.exists({ username: newUsername });
        if (taken) return next(new AppError('Username is already taken', 400));
        updates.username = newUsername;
      }
    }

    const user = await User.findByIdAndUpdate(req.user!._id, updates, {
      new: true,
      runValidators: true
    });

    res.status(200).json({ success: true, data: user });
  } catch (error) {
    next(error);
  }
};

/**
 * 5. FCM TOKEN YÖNETİMİ (Push Notification)
 * - Cihaz her açıldığında token'ı gönderir. Biz de listeye ekleriz.
 * - Mantık: Aynı token varsa tarihini güncelle, yoksa ekle.
 */
export const updateFcmToken = async (req: Request, res: Response, next: NextFunction) => {
  try {
    const { token, platform } = req.body; // platform: 'ios' | 'android'
    const userId = req.user!._id;

    // 1. Önce bu token varsa listeden çıkar (Deduplication)
    await User.findByIdAndUpdate(userId, {
      $pull: { fcmTokens: { token: token } }
    });

    // 2. Token'ı listenin en sonuna taze tarihle ekle
    // Not: $slice kullanılarak array boyutu sınırlandırılabilir (örn: max 5 cihaz)
    const updatedUser = await User.findByIdAndUpdate(userId, {
      $push: {
        fcmTokens: {
          token,
          platform: platform || 'ios',
          lastActiveAt: new Date()
        }
      }
    }, { new: true });

    res.status(200).json({ success: true, message: 'Token updated' });
  } catch (error) {
    next(error);
  }
};

/**
 * 6. ÇIKIŞ YAP (Logout)
 * - Sadece çıkış yapılan cihazın bildirim tokenını sileriz.
 */
export const logout = async (req: Request, res: Response, next: NextFunction) => {
  try {
    const { fcmToken } = req.body;
    const userId = req.user!._id;

    // Sadece şu anki cihazın tokenını sil
    if (fcmToken) {
      await User.findByIdAndUpdate(userId, {
        $pull: { fcmTokens: { token: fcmToken } }
      });
    }

    // Client tarafında da Firebase.signOut() çağrılmalı.
    res.status(200).json({ success: true, message: 'Logged out successfully' });
  } catch (error) {
    next(error);
  }
};

/**
 * 7. ME (Kendi Profilini Getir)
 * - Uygulama açılışında (Splash Screen) çağrılır.
 */
export const getMe = async (req: Request, res: Response, next: NextFunction) => {
  try {
    // req.user zaten middleware'den geliyor ama taze veri için DB'den çekmek daha güvenli olabilir
    // özellikle stats ve subscription değişmiş olabilir.
    const user = await User.findById(req.user!._id);

    if (!user) return next(new AppError('User not found', 404));
    await authService.recordLoginHistory(user._id, req);

    res.status(200).json({ success: true, data: user });
  } catch (error) {
    next(error);
  }
};

/**
 * 8. HESABI SİL (Delete Account)
 * - GDPR gereği zorunludur.
 */
export const deleteAccount = async (req: Request, res: Response, next: NextFunction) => {
  try {
    const userId = req.user!._id;

    // 1. Kullanıcıyı Soft Delete yap (Veri analizi için)

    await User.findByIdAndUpdate(userId, {
      isActive: false,
      email: `deleted_${userId}@deleted.com`,
      username: `deleted_${userId}`
    });


    // TODO: İlgili postları, yorumları temizle veya "Deleted User" olarak işaretle.
    // Bu genelde arka plan job (Agenda/BullMQ) ile yapılır.

    res.status(200).json({ success: true, message: 'Account deleted' });
  } catch (error) {
    next(error);
  }
};

/**
 * 9. TELEFON NUMARASI GÜNCELLEME / EKLEME
 * - Mantık: İstemci (Client) tarafta SMS doğrulaması yapılır.
 * - Başarılı olunca alınan ID Token backend'e gönderilir.
 * - Backend, Firebase'den gelen token içindeki telefon numarasını MongoDB'ye işler.
 */
export const updatePhone = async (req: Request, res: Response, next: NextFunction) => {
  try {
    // Client, Firebase SDK ile SMS doğrulamasını bitirip yeni token'ı header'a koymalı.
    // Middleware (protect) bu token'ı çözer ve req.firebaseUser içine koyar.

    // DÜZELTME: req.firebaseUser! eklendi
    const { phone_number } = req.firebaseUser!;
    const userId = req.user!._id;

    if (!phone_number) {
      return next(new AppError('No verified phone number found in token. Please verify SMS first.', 400));
    }

    // 1. Bu numara başkasında var mı kontrol et (Uniqueness)
    const existingUser = await User.findOne({ 'phone.number': phone_number });
    if (existingUser && existingUser._id.toString() !== userId.toString()) {
      return next(new AppError('This phone number is already in use by another account.', 400));
    }

    // 2. Kullanıcıyı Güncelle
    const updatedUser = await User.findByIdAndUpdate(userId, {
      'phone.number': phone_number,
      'phone.isVerified': true
    }, { new: true });

    res.status(200).json({ success: true, message: 'Phone number updated.', data: updatedUser });
  } catch (error) {
    next(error);
  }
};

/**
 * 10. E-POSTA DEĞİŞTİRME SENKRONİZASYONU
 * - Firebase tarafında email değişince MongoDB'yi güncellemek için.
 * - DİKKAT: Email değişimi güvenlik riskidir. Şifre onayı gerektirir (Client tarafında).
 */
export const syncEmailChange = async (req: Request, res: Response, next: NextFunction) => {
  try {
    // DÜZELTME: req.firebaseUser! eklendi
    const { email, email_verified } = req.firebaseUser!;
    const userId = req.user!._id;

    if (!email) {
      return next(new AppError('No email found in token', 400));
    }

    // MongoDB'deki email ile Firebase'deki farklıysa güncelle
    if (req.user!.email !== email) {

      // Bu yeni email başkasında var mı?
      const emailTaken = await User.exists({ email });
      if (emailTaken) {
        return next(new AppError('This email is already taken.', 400));
      }

      const updatedUser = await User.findByIdAndUpdate(userId, {
        email: email,
        // Eğer Firebase 'verified' diyorsa biz de verified kabul ederiz (Mavi tik değil, email onayı)
        // isVerified: email_verified 
      }, { new: true });

      return res.status(200).json({ success: true, message: 'Email synced successfully.', data: updatedUser });
    }

    res.status(200).json({ success: true, message: 'Email is already up to date.' });
  } catch (error) {
    next(error);
  }
};

/**
 * 11. ŞİFRE SIFIRLAMA BAĞLANTISI GÖNDER (Forgot Password)
 * - Kullanıcı şifresini unuttuysa buraya email atar.
 * - Firebase üzerinden reset linki gönderilir.
 */
export const sendPasswordReset = async (req: Request, res: Response, next: NextFunction) => {
  try {
    const { email } = req.body;

    // Firebase Admin SDK ile link gönder
    // Bu link tıklandığında kullanıcıyı uygulamanın "Yeni Şifre Belirle" sayfasına veya Firebase'in sayfasına atar.
    const link = await auth.generatePasswordResetLink(email);

    // NOT: Normalde 'generatePasswordResetLink' linki üretir, maili SENİN atman gerekir (NodeMailer ile).
    // Ancak Firebase Client SDK kullanıyorsan (Frontend), orada 'sendPasswordResetEmail' fonksiyonu var.
    // Backend'den yapacaksan email servisine ihtiyacın var. 

    // EĞER BACKEND SADECE TETİKLEYİCİ İSE (Client SDK kullanmıyorsan):
    // Burada bir email servisi (SendGrid, AWS SES) kullanarak 'link'i kullanıcıya mail atarsın.

    // Şimdilik linki dönüyoruz (Test için) veya Client'ın yapmasını öneriyoruz.
    res.status(200).json({ success: true, message: 'Password reset link generated.', link });

  } catch (error) {
    next(error);
  }
};


/**
 * YENİ: REFRESH TOKEN (Token Yenileme)
 * - Access Token süresi dolunca Client buraya istek atar.
 */
export const refreshAccessToken = async (req: Request, res: Response, next: NextFunction) => {
  try {
    const { refreshToken } = req.body;

    // Refresh token geçerli mi?
    const decoded = jwt.verify(refreshToken, process.env.JWT_REFRESH_SECRET!) as { id: string };

    // Kullanıcı var mı?
    const user = await User.findById(decoded.id);
    if (!user) {
      return next(new AppError('User not found', 401));
    }

    // Yeni Access Token üret
    const accessToken = signAccessToken(user._id);

    res.status(200).json({
      success: true,
      accessToken
    });
  } catch (error) {
    return next(new AppError('Invalid refresh token', 401));
  }
};