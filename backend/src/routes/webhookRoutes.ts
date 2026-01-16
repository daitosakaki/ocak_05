import express from 'express';
import { revenueCatWebhook } from '../controllers/webhookController';

const router = express.Router();

router.post('/revenuecat', revenueCatWebhook);

export default router;