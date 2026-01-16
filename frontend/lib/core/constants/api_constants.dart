class ApiConstants {
  // Singleton olmasını engellemek için private constructor
  ApiConstants._();

  // ===========================================================================
  // 🌍 BASE URL
  // ===========================================================================
  // Canlı Sunucu
  static const String baseUrl = 'https://karaoglunihat.com/api';

  // Emulator (Android) için alternatif:
  // static const String baseUrl = 'http://10.0.2.2:5000/api';
  // iOS Simulator için alternatif:
  // static const String baseUrl = 'http://localhost:5000/api';

  // ===========================================================================
  // 🔐 AUTH ROUTES (AuthRemoteDataSource)
  // ===========================================================================
  static const String authLogin = '/auth/login';
  static const String authRegister = '/auth/register'; // Kullanılmasa bile standart
  static const String authMe = '/auth/me';
  static const String authLogout = '/auth/logout';
  static const String authForgotPassword = '/auth/forgot-password';
  static const String authCheckUsername = '/auth/check-username';

  // Profil Güncelleme & Hesap Silme (Auth üzerinden yapılıyorsa)
  static const String authUpdateProfile = '/auth/profile';
  static const String authDeleteAccount = '/auth/delete-account';
  static const String authFcmToken = '/auth/fcm-token';
  static const String authUpdatePhone = '/auth/update-phone';
  static const String authSyncEmail = '/auth/sync-email';

  // ===========================================================================
  // 📝 POST ROUTES (PostRemoteDataSource)
  // ===========================================================================
  // Ana Post Yolu (Create, Delete, GetById için)
  static const String postsBase = '/posts';

  // Listeleme Endpointleri
  static const String postsFeed = '/posts/feed';
  static const String postsSearch = '/posts/search';
  static const String postsTrending = '/posts/trending';

  // Kullanıcıya özel postlar (Kullanım: '$postsUser/$userId')
  static const String postsUser = '/posts/user';

  // --- Post İşlem Suffix'leri (Son ekler) ---
  // Kullanım Örneği: '$postsBase/$postId$postVoteSuffix'

  static const String postVoteSuffix = '/vote';         // POST /posts/:id/vote
  static const String postReplySuffix = '/reply';       // POST /posts/:id/reply
  static const String postRepostSuffix = '/repost';     // POST /posts/:id/repost
  static const String postViewSuffix = '/view';         // POST /posts/:id/view
  static const String postRepliesSuffix = '/replies';   // GET  /posts/:id/replies
  static const String postThreadSuffix = '/thread';     // GET  /posts/:id/thread
  static const String postBookmarkSuffix = '/bookmark'; // POST /posts/:id/bookmark

  // Anket Oylama
  static const String postPollVoteSuffix = '/poll/vote'; // POST /posts/:id/poll/vote

  // ===========================================================================
  // 👤 USER ROUTES (UserRemoteDataSource)
  // ===========================================================================
  // Kullanıcı Temel Yolu (Get User Profile için)
  static const String usersBase = '/users';

  // Sosyal Graph İşlemleri
  // Kullanım: '$usersBase/$userId$userFollowSuffix'
  static const String userFollowSuffix = '/follow';     // POST /users/:id/follow
  static const String userBlockSuffix = '/block';       // POST /users/:id/block
  static const String userFollowersSuffix = '/followers'; // GET /users/:id/followers
  static const String userFollowingsSuffix = '/followings'; // GET /users/:id/followings

  // Yer İmleri (User altında ise)
  static const String usersMyBookmarks = '/users/me/bookmarks';

  // ===========================================================================
  // 💬 CHAT ROUTES (ChatRemoteDataSource)
  // ===========================================================================
  // Sohbet Listesi ve Yeni Sohbet Başlatma
  static const String chatBase = '/chat';

  // Mesaj Gönderme
  static const String chatSendMessage = '/chat/message';

  // Sohbet Geçmişi Suffix
  // Kullanım: '$chatBase/$conversationId$chatMessagesSuffix'
  static const String chatMessagesSuffix = '/messages';

  // ===========================================================================
  // 🔔 NOTIFICATION ROUTES (NotificationRemoteDataSource)
  // ===========================================================================
  // Bildirim Listesi
  static const String notificationsBase = '/notifications';

  // Tümünü Okundu İşaretle
  static const String notificationsReadAll = '/notifications/read-all';

  // Tekil Okundu İşaretle Suffix
  // Kullanım: '$notificationsBase/$notificationId$notificationReadSuffix'
  static const String notificationReadSuffix = '/read';

  // ===========================================================================
  // ⚙️ HEADERS & CONFIGS
  // ===========================================================================
  static const String contentType = 'Content-Type';
  static const String applicationJson = 'application/json';
  static const String authorization = 'Authorization';
  static const String bearer = 'Bearer';
}