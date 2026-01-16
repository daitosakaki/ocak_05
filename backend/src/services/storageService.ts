import { Storage } from '@google-cloud/storage';
import path from 'path';
import { v4 as uuidv4 } from 'uuid';

// Google Cloud Storage Ayarları
const storage = new Storage({
  keyFilename: path.join(__dirname, '../config/service-account-key.json'), // Key dosyanızın yolu
  projectId: 'sizin-google-project-id'
});

const bucketName = 'sizin-bucket-adiniz'; // Örn: social-app-uploads
const bucket = storage.bucket(bucketName);

export class StorageService {
  
  /**
   * Dosyayı GCS'e yükler ve Public URL döner.
   * @param file Multer'dan gelen dosya objesi
   * @param folder Bucket içindeki klasör (örn: 'posts', 'avatars')
   */
  async uploadFile(file: Express.Multer.File, folder: string): Promise<string> {
    return new Promise((resolve, reject) => {
      const { originalname, buffer } = file;
      
      // Benzersiz dosya adı oluştur: posts/uuid-resim.jpg
      const extension = path.extname(originalname);
      const fileName = `${folder}/${uuidv4()}${extension}`;
      
      const blob = bucket.file(fileName);
      
      // Yazma akışı (Stream) başlat
      const blobStream = blob.createWriteStream({
        resumable: false,
        contentType: file.mimetype, // Örn: image/jpeg
      });

      blobStream.on('error', (err) => {
        reject(err);
      });

      blobStream.on('finish', async () => {
        // Dosya yüklendi, public erişim için URL oluştur
        // NOT: Bucket'ınız public değilse burada 'await blob.makePublic()' kullanabilirsiniz.
        
        const publicUrl = `https://storage.googleapis.com/${bucketName}/${fileName}`;
        resolve(publicUrl);
      });

      blobStream.end(buffer);
    });
  }

  /**
   * Dosyayı GCS'den siler
   */
  async deleteFile(fileUrl: string) {
    try {
      // URL'den dosya ismini çıkar: https://storage.../bucket/posts/abc.jpg -> posts/abc.jpg
      const fileName = fileUrl.split(`https://storage.googleapis.com/${bucketName}/`)[1];
      if (fileName) {
        await bucket.file(fileName).delete();
      }
    } catch (error) {
      console.error("GCS Delete Error:", error);
      // Hata olsa bile akışı bozmamak için throw etmeyebiliriz
    }
  }
}

export const storageService = new StorageService();