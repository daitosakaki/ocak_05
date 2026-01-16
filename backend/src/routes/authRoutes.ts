import express from 'express';
import {
  login,
  refreshAccessToken,
  checkUsername,
  completeOnboarding,
  updateProfile,
  updateFcmToken,
  logout,
  getMe,
  deleteAccount,
  updatePhone,
  syncEmailChange,
  sendPasswordReset
} from '../controllers/authController';
import { protect, verifyFirebaseToken } from '../middlewares/authMiddleware';
import { validate } from '../middlewares/validationMiddleware';
import {
  loginSchema,
  refreshTokenSchema,
  onboardingSchema,
  updateProfileSchema,
  fcmTokenSchema,
  logoutSchema,
  passwordResetSchema
} from '../validations/authValidation';

const router = express.Router();

// --- PUBLIC ENDPOINTS ---
router.get('/check-username', checkUsername);
router.post('/forgot-password', validate(passwordResetSchema), sendPasswordReset);

// Token Yenileme (Middleware yok, içeride token kontrolü yapılır)
router.post('/refresh-token', validate(refreshTokenSchema), refreshAccessToken);

// --- LOGIN (Firebase Token ile korunur) ---
// Frontend buraya Firebase ID Token gönderir. Backend bunu doğrular ve JWT Access/Refresh Token döner.
router.post('/login', verifyFirebaseToken, validate(loginSchema), login);

// --- PROTECTED ENDPOINTS (JWT Access Token ile korunur) ---
// Aşağıdaki tüm rotalar için 'protect' middleware'i geçerlidir.
router.use(protect);

router.get('/me', getMe);
router.post('/onboard', validate(onboardingSchema), completeOnboarding);
router.patch('/profile', validate(updateProfileSchema), updateProfile);
router.post('/fcm-token', validate(fcmTokenSchema), updateFcmToken);
router.post('/logout', validate(logoutSchema), logout);
router.delete('/delete-account', deleteAccount);
router.post('/update-phone', updatePhone);
router.post('/sync-email', syncEmailChange);

export default router;