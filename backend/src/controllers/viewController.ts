// src/controllers/viewController.ts
import { Request, Response } from 'express'; 
import PostView from '../models/PostView';
import Post from '../models/Post';

export const registerView = async (req: Request, res: Response) => {
    // Client'ı bekletme (Fire & Forget)
    res.status(200).send();

    try {
        const { postId } = req.params;
        const userId = req.user!._id;

        // View kaydını oluşturmaya çalış
        await PostView.create({
            user: userId,
            post: postId,
            source: req.body.source
        });

        // Başarılı olursa (yani ilk kez görüyorsa), Post sayacını 1 artır
        await Post.findByIdAndUpdate(postId, { $inc: { 'stats.viewsCount': 1 } });

    } catch (error: any) {
        // Eğer hata kodu 11000 ise, bu "Zaten Görüntülemiş" demektir.
        // Bu durumda HİÇBİR ŞEY YAPMA, hatayı yut ve devam et.
        if (error.code === 11000) {
            // console.log("Kullanıcı zaten bu postu görmüş.");
            return;
        }
        
        // Diğer hatalar (Veritabanı bağlantısı vb.) loglanmalı
        console.error("View registration error:", error);
    }
};