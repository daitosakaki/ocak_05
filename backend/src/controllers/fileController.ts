import { Request, Response, NextFunction } from 'express';
import path from 'path';
import fs from 'fs';
import { AppError } from '../utils/appError';
import { verifyUrl } from '../utils/urlSigner';

export const getFile = (req: Request, res: Response, next: NextFunction) => {
  const { filename } = req.params;
  const { e, s } = req.query; 

  if (!e || !s) {
    return next(new AppError('Geçersiz link.', 403));
  }

  const isValid = verifyUrl(filename, e as string, s as string);

  if (!isValid) {
    return next(new AppError('Linkin süresi dolmuş veya geçersiz.', 403));
  }

  // DÜZELTME: process.cwd() kullanımı build sonrası hata almayı engeller.
  // Projenin çalıştığı kök dizinden 'uploads' klasörüne gider.
  const filePath = path.join(process.cwd(), 'uploads', filename);
  
  if (fs.existsSync(filePath)) {
    res.sendFile(filePath);
  } else {
    next(new AppError('Dosya bulunamadı.', 404));
  }
};