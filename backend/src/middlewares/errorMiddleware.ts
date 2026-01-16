import { Request, Response, NextFunction } from 'express';
import { AppError } from '../utils/appError';
import logger from '../utils/logger'; // Import et

export const globalErrorHandler = (err: any, req: Request, res: Response, next: NextFunction) => {
  err.statusCode = err.statusCode || 500;
  err.status = err.status || 'error';

  // Profesyonel Loglama: Hatayı detaylıca kaydet
  logger.error(err.message, { 
    stack: err.stack, 
    path: req.originalUrl,
    method: req.method,
    ip: req.ip
  });

  // Client'a yanıt dön (Production'da detay gizle)
  if (process.env.NODE_ENV === 'development') {
    res.status(err.statusCode).json({
      status: err.status,
      error: err,
      message: err.message,
      stack: err.stack
    });
  } else {
    // Production: Kullanıcıya sadece "Bir hata oluştu" de
    if (err.isOperational) {
      res.status(err.statusCode).json({
        status: err.status,
        message: err.message
      });
    } else {
      // Programlama hatası ise detay verme
      res.status(500).json({
        status: 'error',
        message: 'Something went wrong!'
      });
    }
  }
};