import { Request, Response } from 'express';
import Report from '../models/Report';
import Post from '../models/Post';
import User from '../models/User';

export const createReport = async (req: Request, res: Response) => {
  try {
    const { targetId, targetModel, reason, description } = req.body;
    const reporterId = req.user!._id;

    // 1. Kendi kendini şikayet etmeyi engelle
    if (targetId === reporterId.toString()) {
        return res.status(400).json({ message: "You cannot report yourself." });
    }

    // 2. Şikayet oluştur
    // (Unique index sayesinde aynı kişi 2. kez şikayet ederse hata döner, catch yakalar)
    await Report.create({
      reporter: reporterId,
      targetId,
      targetModel,
      reason,
      description
    });

    // 3. İlgili içeriğin (Post veya User) şikayet sayacını artır
    if (targetModel === 'Post') {
        // Eğer Post ise stats.reportsCount artır
        await Post.findByIdAndUpdate(targetId, { 
            $inc: { 'stats.reportsCount': 1 } 
        });
        
        // BONUS: Otomatik Gizleme Mantığı
        // const post = await Post.findById(targetId);
        // if (post.stats.reportsCount > 10) { post.visibility = 'moderated'; await post.save(); }

    } else if (targetModel === 'User') {
        // User modeli için bir reportsCount alanı tutuyorsan artırabilirsin
        // await User.findByIdAndUpdate(targetId, { $inc: { reportsCount: 1 } });
    }

    res.status(201).json({ success: true, message: "Report received. Thank you." });

  } catch (error: any) {
    // Eğer daha önce şikayet etmişse (Duplicate Key Error)
    if (error.code === 11000) {
        return res.status(400).json({ message: "You have already reported this content." });
    }
    res.status(500).json({ message: "Report failed", error });
  }
};