import winston from 'winston';
import path from 'path';

// Log formatını belirle
const logFormat = winston.format.printf(({ level, message, timestamp, stack }) => {
  return `${timestamp} [${level.toUpperCase()}]: ${stack || message}`;
});

const logger = winston.createLogger({
  level: 'info'  ,
  format: winston.format.combine(
    winston.format.timestamp({ format: 'YYYY-MM-DD HH:mm:ss' }),
    winston.format.errors({ stack: true }), // Hata stack trace'ini yakala
    winston.format.json()
  ),
  defaultMeta: { service: 'super-app-backend' },
  transports: [
    // 1. Hataları ayrı dosyaya yaz
    new winston.transports.File({ 
      filename: path.join('logs', 'error.log'), 
      level: 'error' 
    }),
    // 2. Her şeyi bu dosyaya yaz
    new winston.transports.File({ 
      filename: path.join('logs', 'combined.log') 
    }),
  ],
});

// Eğer geliştirme ortamındaysak (Local), konsola da renkli yazdıralım
if (process.env.NODE_ENV !== 'production') {
  logger.add(new winston.transports.Console({
    format: winston.format.combine(
      winston.format.colorize(),
      winston.format.simple(), // Basit okunabilir format
      logFormat
    ),
  }));
}

export default logger;