import * as express from 'express';
import { DecodedIdToken } from 'firebase-admin/auth';
import { IUser } from '../models/User';

declare global {
  namespace Express {
    interface Request {
      user?: IUser; // JWT protect middleware'i doldurur
      firebaseUser?: DecodedIdToken; // verifyFirebaseToken middleware'i doldurur
    }
  }
}