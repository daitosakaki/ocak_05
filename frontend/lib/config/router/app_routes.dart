class AppRoutes {
  // --- KÖK ---
  static const String splash = '/';
  static const String onboarding = '/onboarding';

  // --- AUTH ---
  static const String login = '/login';
  static const String register = '/register';
  static const String forgotPassword = '/forgot-password';

  // --- ANA AKIŞ (SHELL / TABS) ---
  static const String home = '/home'; // Feed
  static const String explore = '/explore'; // Search
  static const String create = '/create'; // Modal
  static const String createPost = 'create_post';
  static const String createPostPath = '/create-post';
  static const String messages = '/messages';
  static const String notifications = '/notifications';
  static const String profile = '/profile'; // My Profile

  // --- GLOBAL DETAY SAYFALARI (ROOT) ---

  // Ayarlar ve Profil Düzenleme
  static const String settings = '/settings';
  static const String editProfile = '/edit-profile';
  static const String changePassword = '/change-password';

  // İçerik Detayları
  static const String postDetail = '/post/:postId';
  static const String postThread = '/post/:postId/thread';

  // Kullanıcı ve İlişki Detayları
  static const String userProfile = '/user/:userId';
  static const String followersList = '/user/:userId/followers';
  static const String followingList = '/user/:userId/following';

  // Listeler ve Özel Sayfalar
  static const String bookmarks = '/bookmarks'; // Kaydedilenler
  static const String followRequests = '/follow-requests'; // Takip İstekleri (Gizli Hesaplar için)
  static const String blockedUsers = '/blocked-users'; // Engellenenler Listesi

  // Sohbet Detayı
  static const String chatDetail = '/chat/:chatId';

  // --- HELPER FONKSİYONLAR ---
  // Navigasyon yaparken ID'leri path'e gömmek için bunları kullanın:

  /// Post Detay Yolu: /post/12345
  static String postDetailPath(String postId) => '/post/$postId';

  /// Thread Detay Yolu: /post/12345/thread
  static String postThreadPath(String postId) => '/post/$postId/thread';

  /// Kullanıcı Profil Yolu: /user/ahmet123
  static String userProfilePath(String userId) => '/user/$userId';

  /// Takipçiler Listesi Yolu: /user/ahmet123/followers
  static String followersListPath(String userId) => '/user/$userId/followers';

  /// Takip Edilenler Listesi Yolu: /user/ahmet123/following
  static String followingListPath(String userId) => '/user/$userId/following';

  /// Sohbet Detay Yolu: /chat/xyz-conversation-id
  static String chatDetailPath(String chatId) => '/chat/$chatId';
}