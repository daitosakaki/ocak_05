import { Request, Response, NextFunction } from 'express';

export const requirePremiumAndPhone = (req: Request, res: Response, next: NextFunction) => {
    if (!req.user) {
        return res.status(401).json({ message: 'User not found' });
    }

    if (!req.user.isPremium) {
        return res.status(403).json({ message: 'Premium subscription required.' });
    }

    if (!req.user.phone.isVerified) {
        return res.status(403).json({ message: 'Phone verification required.' });
    }

    next();
};