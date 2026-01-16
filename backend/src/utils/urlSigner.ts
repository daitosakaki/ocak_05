import crypto from 'crypto';
import dotenv from 'dotenv';
dotenv.config();

// .env dosyanızda JWT_SECRET veya özel bir CDN_SECRET olsun
const SECRET = process.env.JWT_ACCESS_SECRET || 'cok_gizli_imza_anahtari'; 

/**
 * Dosya yolu için geçerlilik süreli imzalı URL üretir
 * @param filePath Dosyanın adı (örn: image.jpg)
 * @param expiresInMinutes Link kaç dakika yaşasın? (Instagram genelde 60 dk verir)
 */
export const signUrl = (filename: string, expiresInMinutes: number = 60): string => {
  // Bitiş zamanı (Unix Timestamp)
  const expires = Date.now() + (expiresInMinutes * 60 * 1000);
  
  // İmzalanacak veri: DosyaAdı + BitişTarihi
  const dataToSign = `${filename}:${expires}`;

  // HMAC SHA256 ile imza oluştur
  const signature = crypto
    .createHmac('sha256', SECRET)
    .update(dataToSign)
    .digest('hex');

  // Örn: http://api.com/uploads/resim.jpg?e=1709999&s=ab123...
  return `${process.env.BASE_URL}/uploads/${filename}?e=${expires}&s=${signature}`;
};

/**
 * Gelen isteğin imzasını doğrular
 */
export const verifyUrl = (filename: string, expires: string, originalSignature: string): boolean => {
  // 1. Süre dolmuş mu?
  if (Date.now() > parseInt(expires)) return false;

  // 2. İmzayı yeniden hesapla
  const dataToSign = `${filename}:${expires}`;
  const expectedSignature = crypto
    .createHmac('sha256', SECRET)
    .update(dataToSign)
    .digest('hex');

  // 3. Eşleşiyor mu? (Timing attack korumalı karşılaştırma)
  return crypto.timingSafeEqual(
    Buffer.from(originalSignature),
    Buffer.from(expectedSignature)
  );
};