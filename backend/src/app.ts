import express, { Request, Response, NextFunction } from 'express';
import cors from 'cors';
import path from 'path';
import helmet from 'helmet';
import { AppError } from './utils/appError';
import compression from 'compression';
import rateLimit from 'express-rate-limit';
import morgan from 'morgan';
import logger from './utils/logger';
import { globalErrorHandler } from './middlewares/errorMiddleware';


// Route Imports
import authRoutes from './routes/authRoutes';
import userRoutes from './routes/userRoutes';
import postRoutes from './routes/postRoutes';
import reportRoutes from './routes/reportRoutes';
import notificationRoutes from './routes/notificationRoutes';
import chatRoutes from './routes/chatRoutes';
import fileRoutes from './routes/fileRoutes';


const app = express();

app.set('trust proxy', 1);

// Logger Setup
const morganFormat = ':method :url :status :response-time ms - :res[content-length]';
app.use(morgan(morganFormat, {
    stream: {
        write: (message) => {
            logger.info(message.trim());
        },
    },
}));
// --- Global Middlewares ---
app.use(helmet()); // Güvenlik headerları
app.use(cors());   // Farklı domainlerden erişim izni
app.use(express.json({ limit: '10kb' })); // Body parser (JSON)
app.use(compression()); // Yanıtları sıkıştırır (JSON boyutunu %70 küçültebilir)

// Rate Limiting (Örnek: 15 dakikada maksimum 100 istek)
const limiter = rateLimit({
    windowMs: 15 * 60 * 1000,
    max: 100,
    message: 'Too many requests from this IP, please try again later.',
    validate: {
        xForwardedForHeader: false,
    },
    standardHeaders: true,
    legacyHeaders: false,
});

app.use('/api', limiter);
// Static Files
app.use('/uploads', fileRoutes);
// --- Routes ---
app.use('/api/auth', authRoutes);
app.use('/api/posts', postRoutes);
app.use('/api/users', userRoutes);
app.use('/api/reports', reportRoutes);
app.use('/api/notifications', notificationRoutes);
app.use('/api/chat', chatRoutes);

// 404 Handler
app.all(/(.*)/, (req: Request, res: Response, next: NextFunction) => {
    next(new AppError(`Can't find ${req.originalUrl} on this server!`, 404));
});

app.use(globalErrorHandler);

/*
// Global Error Handler
app.use((err: any, req: Request, res: Response, next: NextFunction) => {
    const statusCode = err.statusCode || 500;
    const status = err.status || 'error';

    res.status(statusCode).json({
        success: false,
        status: status,
        message: err.message,
        stack: process.env.NODE_ENV === 'development' ? err.stack : undefined
    });
});
*/

export default app;