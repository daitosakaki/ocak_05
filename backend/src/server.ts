import mongoose from 'mongoose';
import dotenv from 'dotenv';
import app from './app';
import logger from './utils/logger';

dotenv.config();

const PORT = process.env.PORT || 5000;
const MONGO_URI = process.env.MONGO_URI || '';


const server = app.listen(PORT, () => {
    console.log(`🚀 Server running on port ${PORT}`);
});

mongoose.connect(MONGO_URI)
  .then(() => logger.info('✅ MongoDB connection successful'))
  .catch((err) => {
      console.error('❌ MongoDB connection error:', err);
      logger.error(`❌ MongoDB connection error: ${err}`);
      // DB bağlanamazsa sunucuyu kapat
      server.close(() => process.exit(1));
  });


// Unhandled Rejection kısmında da server.close() kullanın:
process.on('unhandledRejection', (err: any) => {
  console.log('UNHANDLED REJECTION! 💥 Shutting down...');
  console.log(err.name, err.message);
  server.close(() => {
    process.exit(1);
  });
});