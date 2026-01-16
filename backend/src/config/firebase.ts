import admin from 'firebase-admin';
import dotenv from 'dotenv';
import path from 'path';

dotenv.config();

// JSON dosyasının yolunu belirle
const serviceAccountPath = path.resolve(__dirname, '../../serviceAccountKey.json');

// Eğer daha önce başlatılmadıysa başlat
if (!admin.apps.length) {
  try {
    admin.initializeApp({
      credential: admin.credential.cert(serviceAccountPath),
      // Storage veya Database URL gerekiyorsa buraya eklenebilir:
      // storageBucket: "senin-projen.appspot.com"
    });
    console.log('🔥 Firebase Admin initialized successfully');
  } catch (error) {
    console.error('Firebase admin initialization error', error);
  }
}

export const auth = admin.auth(); // Auth servisini dışarı aç
export const messaging = admin.messaging(); // Bildirim (FCM) servisini dışarı aç
export default admin;