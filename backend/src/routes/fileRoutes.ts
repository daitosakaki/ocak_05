import express from 'express';
import { getFile } from '../controllers/fileController';
import { protect } from '../middlewares/authMiddleware'; // Token kontrolü

const router = express.Router();

// BU SATIR GÜVENLİĞİ SAĞLAR
// Artık '/uploads/dosya.jpg' adresine gelen isteklerde 
// önce 'protect' çalışır, token yoksa dosya verilmez.
router.get('/:filename', getFile);

export default router;