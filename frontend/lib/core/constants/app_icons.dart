import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';

class AppIcons {
  AppIcons._();

  // ===========================================================================
  // 1. GENERAL & NAVIGATION (Navigasyon)
  // ===========================================================================
  static const IconData home = CupertinoIcons.house_fill;
  static const IconData homeOutline = CupertinoIcons.house;
  static const IconData search = CupertinoIcons.search;
  static const IconData menu = Icons.menu_rounded;
  static const IconData settings = Icons.settings_rounded;
  static const IconData moreVert = Icons.more_vert_rounded;
  static const IconData moreHoriz = Icons.more_horiz_rounded;
  static const IconData back = Icons.arrow_back_ios_new_rounded;
  static const IconData forward = Icons.arrow_forward_ios_rounded;
  static const IconData close = Icons.close_rounded;
  static const IconData add = Icons.add_rounded;
  static const IconData remove = Icons.remove_rounded;
  static const IconData check = Icons.check_rounded;
  static const IconData trash = Icons.delete_outline_rounded;
  static const IconData edit = Icons.edit_rounded;
  static const IconData share = Icons.share_rounded;
  static const IconData refresh = Icons.refresh_rounded;
  static const IconData errorOutline = Icons.error_outline_rounded;
  static const IconData info = Icons.info_outline;
  static const IconData delete = Icons.delete_outline;
  static const IconData expandMore = Icons.expand_more;
  static const IconData doneAll = Icons.done_all;
  static const IconData checkCircle = Icons.check_circle;
  static const IconData link = Icons.link;

  // Clipboard & Input
  static const IconData copy = Icons.content_copy_rounded;
  static const IconData paste = Icons.content_paste_rounded;
  static const IconData visible = Icons.visibility_rounded;
  static const IconData invisible = Icons.visibility_off_rounded;

  // SAVING & ARCHIVING (Kaydetme İşlemleri - YENİ EKLENENLER)
  static const IconData save = Icons.save_rounded;
  static const IconData saveAlt = Icons.save_alt_rounded;
  static const IconData archive = Icons.archive_rounded;
  static const IconData unarchive = Icons.unarchive_rounded;
  static const IconData download = Icons.download_rounded;
  static const IconData downloadDone = Icons.download_done_rounded;

  // ===========================================================================
  // 2. USER & PROFILE (Kullanıcı)
  // ===========================================================================
  static const IconData user = CupertinoIcons.person_fill;
  static const IconData userOutline = CupertinoIcons.person;
  static const IconData users = Icons.group_rounded;
  static const IconData userAdd = Icons.person_add_rounded;
  static const IconData userBlock = Icons.block_rounded;
  static const IconData logout = Icons.logout_rounded;
  static const IconData login = Icons.login_rounded;
  static const IconData privacy = Icons.privacy_tip_rounded;
  static const IconData verified = Icons.verified_rounded;
  static const IconData messages = CupertinoIcons.chat_bubble_2;
  static const IconData password = Icons.lock_outline;
  static const IconData email = Icons.email_outlined;
  static const IconData google = Icons.g_mobiledata;
  static const IconData apple = Icons.apple;
  static const IconData addPhoto = Icons.add_a_photo_outlined;

  // ===========================================================================
  // 3. SOCIAL FEED (Sosyal)
  // ===========================================================================
  static const IconData post = Icons.post_add;
  static const IconData postAdd = Icons.post_add;
  static const IconData likeOutline = Icons.thumb_up_outlined;
  static const IconData likeActive = Icons.thumb_up_rounded;
  static const IconData dislikeOutline = Icons.thumb_down_outlined;
  static const IconData dislikeActive = Icons.thumb_down_rounded;
  static const IconData replyOutline = Icons.chat_bubble_outline_rounded;
  static const IconData replyActive = Icons.chat_bubble;
  static const IconData send = Icons.send_rounded;
  static const IconData analytics = Icons.analytics_outlined;
  static const IconData clear = Icons.clear;

  // Bookmarking (Koleksiyona Ekleme)
  static const IconData bookmark = Icons.bookmark_border_rounded;
  static const IconData bookmarkActive = Icons.bookmark_rounded;
  static const IconData collection = Icons.collections_bookmark_rounded;

  // Post Actions
  static const IconData repost = CupertinoIcons.arrow_2_squarepath;
  static const IconData quote = Icons.format_quote_rounded;
  static const IconData hidePost = Icons.visibility_off_outlined;
  static const IconData report = Icons.report_problem;
  static const IconData pin = Icons.push_pin_rounded;

  // Media Types
  static const IconData poll = Icons.poll_rounded;
  static const IconData hashtag = Icons.tag_rounded;
  static const IconData mention = Icons.alternate_email_rounded;
  static const IconData image = Icons.image_rounded;
  static const IconData video = Icons.movie_rounded;
  static const IconData camera = Icons.camera_alt_rounded;
  static const IconData gallery = Icons.photo_library_rounded;
  static const IconData brokenImage = Icons.broken_image;

  // ===========================================================================
  // 4. FINANCE (Finans)
  // ===========================================================================
  static const IconData wallet = Icons.account_balance_wallet_rounded;
  static const IconData bank = Icons.account_balance_rounded;
  static const IconData creditCard = Icons.credit_card_rounded;
  static const IconData money = Icons.attach_money_rounded;
  static const IconData coins = Icons.monetization_on_rounded;

  // Market
  static const IconData trendUp = Icons.trending_up_rounded;
  static const IconData trendDown = Icons.trending_down_rounded;
  static const IconData chart = Icons.show_chart_rounded;
  static const IconData candlestick = Icons.candlestick_chart_rounded;
  static const IconData exchange = Icons.currency_exchange_rounded;
  static const IconData history = Icons.history_rounded;
  static const IconData bill = Icons.receipt_long_rounded;

  // ===========================================================================
  // 5. BUSINESS (İşletme)
  // ===========================================================================
  static const IconData shop = Icons.storefront_rounded;
  static const IconData calendar = Icons.calendar_month_rounded;
  static const IconData calendarAdd = Icons.edit_calendar_rounded;
  static const IconData time = Icons.access_time_rounded;
  static const IconData location = Icons.location_on_rounded;
  static const IconData map = Icons.map_rounded;
  static const IconData phone = Icons.phone_rounded;
  static const IconData chat = Icons.chat_rounded;
  static const IconData star = Icons.star_rounded;

  // ===========================================================================
  // 6. MEDIA PLAYER & CONTROLS (Video/Müzik Kontrolleri - GÜNCELLENDİ)
  // ===========================================================================
  static const IconData music = Icons.music_note_rounded;
  static const IconData playlist = Icons.queue_music_rounded;

  // Basic Controls
  static const IconData play = Icons.play_circle_fill_rounded;
  static const IconData pause = Icons.pause_circle_filled_rounded;
  static const IconData stop = Icons.stop_circle_rounded;
  static const IconData skipNext = Icons.skip_next_rounded;
  static const IconData skipPrev = Icons.skip_previous_rounded;

  // Seek & Rewind (Sarma İşlemleri - EKLENDİ)
  static const IconData fastForward = Icons.fast_forward_rounded;
  static const IconData fastRewind = Icons.fast_rewind_rounded;
  static const IconData forward10 = Icons.forward_10_rounded;
  static const IconData replay10 = Icons.replay_10_rounded;
  static const IconData forward30 = Icons.forward_30_rounded;
  static const IconData replay30 = Icons.replay_30_rounded;

  // Screen & View Controls (Ekran Ayarları - EKLENDİ)
  static const IconData fullScreen = Icons.fullscreen_rounded;
  static const IconData exitFullScreen = Icons.fullscreen_exit_rounded;
  static const IconData fitScreen = Icons.fit_screen_rounded;
  static const IconData aspectRatio = Icons.aspect_ratio_rounded;
  static const IconData pictureInPic = Icons.picture_in_picture_alt_rounded;

  // Volume
  static const IconData volumeUp = Icons.volume_up_rounded;
  static const IconData volumeOff = Icons.volume_off_rounded;
  static const IconData cast = Icons.cast_connected_rounded;

  // ===========================================================================
  // 7. E-COMMERCE (E-Ticaret)
  // ===========================================================================
  static const IconData cart = Icons.shopping_cart_rounded;
  static const IconData tag = Icons.local_offer_rounded;
  static const IconData delivery = Icons.local_shipping_rounded;
  static const IconData gift = Icons.card_giftcard_rounded;

  // ===========================================================================
  // 8. NOTIFICATIONS (Bildirimler)
  // ===========================================================================
  static const IconData notifications = Icons.notifications_none_rounded;
  static const IconData bell = CupertinoIcons.bell_fill;
  static const IconData bellOutline = CupertinoIcons.bell;
  static const IconData bellActive = Icons.notifications_active_rounded;
  static const IconData notificationOff = Icons.notifications_off_outlined;
}
