import express from 'express';
import { createReport } from '../controllers/reportController';
import { protect } from '../middlewares/authMiddleware';

const router = express.Router();

// Şikayet etmek için giriş yapmış olmak yeterli (Premium şartı genelde aranmaz)
router.post('/', protect, createReport);

export default router;