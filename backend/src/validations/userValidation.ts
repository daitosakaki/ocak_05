import Joi from 'joi';

// 1. Kullanıcı Şikayet Etme
export const reportUserSchema = Joi.object({
  reason: Joi.string()
    .valid(
      'spam',
      'inappropriate_content',
      'harassment',
      'impersonation',
      'hate_speech',
      'other'
    )
    .required()
    .messages({
      'any.only': 'Invalid report reason.',
    }),
  description: Joi.string().trim().max(1000).allow('').optional(),
});
