import express from 'express';
import { generateBackupCodes, revokeAllSessions } from '../controllers/securityController';
import { protect } from '../middlewares/authMiddleware';

const router = express.Router();

router.use(protect);

router.post('/generate-codes', generateBackupCodes);
router.post('/revoke-sessions', revokeAllSessions);

export default router;