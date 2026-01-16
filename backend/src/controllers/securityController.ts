import { Request, Response } from 'express';
import crypto from 'crypto';
import bcrypt from 'bcryptjs';
import { auth } from '../config/firebase'; // Firebase Admin
import User from '../models/User';

// 1. Yedek Kod Üretme (Backup Codes)
export const generateBackupCodes = async (req: Request, res: Response) => {
  try {
    const codes: string[] = [];
    const hashedCodes: { code: string; used: boolean }[] = [];

    // 10 tane rastgele kod üret (Örn: A1B-2C3)
    for (let i = 0; i < 10; i++) {
      const rawCode = crypto.randomBytes(3).toString('hex').toUpperCase(); // 6 karakter
      const formattedCode = `${rawCode.slice(0, 3)}-${rawCode.slice(3)}`; // Okunabilir format
      
      codes.push(formattedCode); // Kullanıcıya göstereceğimiz ham kod

      // Veritabanına hashleyerek kaydet (Admin bile göremez)
      const salt = await bcrypt.genSalt(10);
      const hashed = await bcrypt.hash(formattedCode, salt);
      hashedCodes.push({ code: hashed, used: false });
    }

    // Kullanıcıya kaydet
    const user = await User.findById(req.user!._id);
    if (!user) return res.status(404).send("User not found");

    user.security.backupCodes = hashedCodes;
    await user.save();

    // DİKKAT: Kodları sadece bu aşamada, bir kereliğine client'a dönüyoruz.
    res.status(200).json({ 
      success: true, 
      message: "Save these codes securely! They won't be shown again.",
      codes: codes 
    });

  } catch (error) {
    res.status(500).json({ message: 'Error generating codes' });
  }
};

// 2. Kill Switch (Tüm Oturumları Kapat)
export const revokeAllSessions = async (req: Request, res: Response) => {
  try {
    const uid = req.user!.firebaseUid;

    // A. Firebase tarafındaki tokenları iptal et
    await auth.revokeRefreshTokens(uid);

    // B. MongoDB'ye zaman damgası bas (Middleware'imiz bunu kontrol edecek)
    const user = await User.findOne({ firebaseUid: uid });
    if (user) {
        user.security.tokensRevokedAt = new Date();
        await user.save();
    }

    res.status(200).json({ success: true, message: "All devices signed out successfully." });

  } catch (error) {
    res.status(500).json({ message: 'Revoke failed' });
  }
};