import Joi from 'joi';

// Paylaşılan username şeması
const usernameSchema = Joi.string()
  .trim()
  .min(3)
  .max(30)
  .regex(/^[a-z0-9_.]+$/) // Sadece küçük harf, rakam, _ ve .
  .messages({
    'string.pattern.base': 'Username can only contain lowercase letters, numbers, underscores, and periods.',
    'string.min': 'Username must be at least 3 characters long.',
    'string.max': 'Username cannot be more than 30 characters long.',
  });

// 1. Giriş (Cihaz Bilgileri)
export const loginSchema = Joi.object({
  fcmToken: Joi.string().optional(),
  platform: Joi.string().valid('ios', 'android').optional(),
  deviceInfo: Joi.object().optional(),
  publicKey: Joi.string().optional().allow(''),
});

// 2. Onboarding (Profil Tamamlama)
export const onboardingSchema = Joi.object({
  username: usernameSchema.required(),
  firstName: Joi.string().trim().min(2).max(50).required(),
  bio: Joi.string().trim().max(160).allow('').optional(),
});

// 3. Profil Güncelleme
export const updateProfileSchema = Joi.object({
  username: usernameSchema,
  firstName: Joi.string().trim().min(2).max(50),
  lastName: Joi.string().trim().max(50),
  bio: Joi.string().trim().max(160).allow(''),
  website: Joi.string().uri({ scheme: ['http', 'https'] }).allow(''),
  profileImage: Joi.string().allow(''),
  headerImage: Joi.string().allow(''),
  settings: Joi.object(), // Daha detaylı ayar şeması eklenebilir
})
.or('username', 'firstName', 'lastName', 'bio', 'website', 'profileImage', 'headerImage', 'settings') // En az bir alan güncellenmeli
.messages({
  'object.missing': 'At least one field must be provided for update.',
});


// 4. Şifre Sıfırlama İsteği
export const passwordResetSchema = Joi.object({
  email: Joi.string().email().required(),
});

// 5. Token Yenileme
export const refreshTokenSchema = Joi.object({
  refreshToken: Joi.string().trim().required(),
});

// 6. FCM Token Güncelleme
export const fcmTokenSchema = Joi.object({
    token: Joi.string().required(),
    platform: Joi.string().valid('ios', 'android').optional(),
});

// 7. Logout
export const logoutSchema = Joi.object({
    fcmToken: Joi.string().trim().required(),
});
