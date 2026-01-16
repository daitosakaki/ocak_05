import Joi from 'joi';

// Yeniden kullanılabilir MongoDB ID şeması
const mongoIdSchema = Joi.string().hex().length(24).messages({
  'string.hex': 'Geçersiz ID formatı',
  'string.length': 'Geçersiz ID formatı',
});

// 1. Sohbet Başlat veya Getir
export const getOrCreateConversationSchema = Joi.object({
  targetUserId: mongoIdSchema.required(),
});

// 2. Mesaj Gönder (Revize Edildi)
export const sendMessageSchema = Joi.object({
  conversationId: mongoIdSchema.required(),
  
  // Controller mantığında hedef kullanıcıyı conversation içinden buluyoruz.
  // Bu yüzden targetUserId'yi göndermek zorunda değiliz.
  targetUserId: mongoIdSchema.optional(), 

  content: Joi.string().trim().allow('').optional(),
  
  type: Joi.string().valid('text', 'image', 'video', 'audio', 'file').default('text'),
  
  // Controller'da kullandığımız mediaUrl desteğini buraya ekliyoruz:
  mediaUrl: Joi.string().uri().optional().allow(null, ''),

  // Detaylı attachment desteği (opsiyonel)
  attachments: Joi.array().items(
    Joi.object({
      type: Joi.string().optional(),
      url: Joi.string().uri().required(),
      fileName: Joi.string().optional(), // 'filename' yerine 'fileName' (Model ile uyum için camelCase)
      mimeType: Joi.string().optional(),
      size: Joi.number().optional(),
    })
  ).optional()

}).or('content', 'mediaUrl', 'attachments'); // En az biri dolu olmalı (Mesaj boş gidemez)

// 3. Okundu Olarak İşaretle
export const markAsReadSchema = Joi.object({
  conversationId: mongoIdSchema.required(),
});