// backend/src/utils/tokenUtils.ts
import jwt from 'jsonwebtoken';
import mongoose from 'mongoose';

export const signAccessToken = (userId: mongoose.Types.ObjectId | string) => {
    return jwt.sign({ id: userId }, process.env.JWT_ACCESS_SECRET!, {
        expiresIn: process.env.JWT_ACCESS_EXPIRES_IN
    });
};

export const signRefreshToken = (userId: mongoose.Types.ObjectId | string) => {
    return jwt.sign({ id: userId }, process.env.JWT_REFRESH_SECRET!, {
        expiresIn: process.env.JWT_REFRESH_EXPIRES_IN
    });
};