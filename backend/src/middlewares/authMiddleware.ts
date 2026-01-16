import { Request, Response, NextFunction } from 'express';
import { auth } from '../config/firebase';
import jwt from 'jsonwebtoken';
import User from '../models/User';
import { AppError } from '../utils/appError';

// 1. LOGIN İÇİN: Firebase Token Doğrulama
// Client, Firebase'den aldığı ID Token'ı gönderir.
export const verifyFirebaseToken = async (req: Request, res: Response, next: NextFunction) => {
  let token;
  if (req.headers.authorization && req.headers.authorization.startsWith('Bearer')) {
    token = req.headers.authorization.split(' ')[1];
  }

  if (!token) {
    return next(new AppError('No token provided. Please login with Firebase.', 401));
  }

  try {
    const decodedToken = await auth.verifyIdToken(token);
    // Token geçerli, bilgileri request'e ekle
    req.firebaseUser = decodedToken;
    next();
  } catch (error) {
    return next(new AppError('Invalid Firebase ID token', 401));
  }
};

// 2. GENEL KORUMA: JWT Access Token Doğrulama
// Client, bizim ürettiğimiz Access Token'ı gönderir.
export const protect = async (req: Request, res: Response, next: NextFunction) => {
  let token;
  if (req.headers.authorization && req.headers.authorization.startsWith('Bearer')) {
    token = req.headers.authorization.split(' ')[1];
  }

  if (!token) {
    return next(new AppError('You are not logged in! Please log in to get access.', 401));
  }

  try {
    // a. JWT'yi doğrula
    const decoded = jwt.verify(token, process.env.JWT_ACCESS_SECRET!) as { id: string };

    // b. Kullanıcı veritabanında hala var mı?
    const currentUser = await User.findById(decoded.id);
    if (!currentUser) {
      return next(new AppError('The user belonging to this token no longer exists.', 401));
    }

    // c. (Opsiyonel) Şifre değiştikten sonra token alındı mı kontrolü buraya eklenebilir.

    req.user = currentUser;
    next();
  } catch (error) {
    return next(new AppError('Invalid or expired access token', 401));
  }
};