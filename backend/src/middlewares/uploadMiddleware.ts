import multer from 'multer';
import path from 'path';
import fs from 'fs';
import { Request } from 'express';

// Dosyaların kaydedileceği klasör
const uploadDir = 'uploads/';

// Klasör yoksa oluştur
if (!fs.existsSync(uploadDir)) {
  fs.mkdirSync(uploadDir, { recursive: true });
}

// Depolama Ayarları
const storage = multer.diskStorage({
  destination: (req, file, cb) => {
    cb(null, uploadDir);
  },
  filename: (req, file, cb) => {
    // Uzantıyı al ve küçük harfe çevir (örn: .JPG -> .jpg)
    const ext = path.extname(file.originalname).toLowerCase();

    // Benzersiz, tahmin edilemez ve URL dostu bir dosya ismi oluştur
    // Örn: 170982342-94823423.jpg
    const uniqueSuffix = `${Date.now()}-${Math.round(Math.random() * 1E9)}`;
    
    cb(null, `${uniqueSuffix}${ext}`);
  }
});

// Dosya Filtresi (Güvenlik ve Format Kontrolü)
const fileFilter = (req: Request, file: Express.Multer.File, cb: multer.FileFilterCallback) => {
  // İzin verilen dosya türleri
  const allowedMimeTypes = [
    // Resimler
    'image/jpeg',
    'image/png',
    'image/jpg',
    'image/webp',
    'image/gif',
    // Videolar
    'video/mp4',
    'video/mpeg',
    'video/quicktime', // iPhone (.mov) desteği için kritik
    'video/webm'
  ];

  if (allowedMimeTypes.includes(file.mimetype)) {
    cb(null, true);
  } else {
    // Hata durumunda Multer'a hata nesnesi gönderiyoruz
    // (Frontend'de 500 veya 400 hatası olarak yakalanır)
    cb(new Error('Desteklenmeyen dosya formatı! Sadece resim (jpg, png, webp) ve video (mp4, mov) yükleyebilirsiniz.') as any, false);
  }
};

export const upload = multer({ 
  storage: storage,
  limits: { 
    fileSize: 50 * 1024 * 1024, // 50MB (Dosya başı limit)
    files: 10 // Tek seferde maksimum dosya sayısı
  },
  fileFilter: fileFilter
});