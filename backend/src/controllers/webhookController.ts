import { Request, Response } from 'express';
import { handleWebhook } from '../services/subscriptionService';

export const revenueCatWebhook = async (req: Request, res: Response) => {
    try {
        // Auth Header kontrolü
        const authHeader = req.headers.authorization;
        if (!authHeader || authHeader !== process.env.REVENUECAT_WEBHOOK_SECRET) {
            return res.status(401).send("Unauthorized");
        }

        await handleWebhook(req.body.event);
        res.status(200).send("OK");
    } catch (error) {
        console.error(error);
        res.status(500).send("Webhook Error");
    }
};