import Joi from 'joi';

// 1. Gönderi Oluşturma ve Yorum Yapma
export const createPostSchema = Joi.object({
  text: Joi.string().trim().max(1000).allow(''), // Metin boş olabilir (eğer resim varsa)
  pollOptions: Joi.array().items(Joi.string().trim().min(1).max(100)).min(2).max(5), // Anket varsa en az 2, en fazla 5 seçenek
  visibility: Joi.string().valid('public', 'followers', 'private').default('public'),

  // text veya pollOptions'dan en az birinin olması gerektiğini belirtir.
  // Not: Dosya yüklemeleri (resim/video) bu şema dışında (multer ile) ele alınır.
  // Bu yüzden sadece metin ve anketin varlığını kontrol ediyoruz.
}).or('text', 'pollOptions');


// 2. Oylama (Like/Dislike)
export const toggleVoteSchema = Joi.object({
  type: Joi.string().valid('like', 'dislike').required(),
});


// 3. Anket Oylama
export const votePollSchema = Joi.object({
  optionId: Joi.string().trim().required(),
});

// 4. Repost / Alıntı
export const repostSchema = Joi.object({
    text: Joi.string().trim().max(1000).allow(''), // Alıntı metni boş olabilir
});
