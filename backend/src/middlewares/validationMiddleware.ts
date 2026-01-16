import { Request, Response, NextFunction } from 'express';
import { Schema } from 'joi';
import { AppError } from '../utils/appError';

export const validate = (schema: Schema) => {
  return (req: Request, res: Response, next: NextFunction) => {
    const { error } = schema.validate(req.body, {
      abortEarly: false, // Return all errors
      stripUnknown: true, // Remove unknown fields
    });

    if (error) {
      // Get all error messages and join them
      const errorMessages = error.details.map((detail) => detail.message).join(', ');
      return next(new AppError(errorMessages, 400));
    }

    next();
  };
};
