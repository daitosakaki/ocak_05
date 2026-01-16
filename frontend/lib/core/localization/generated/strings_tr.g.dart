///
/// Generated file. Do not edit.
///
// coverage:ignore-file
// ignore_for_file: type=lint, unused_import
// dart format off

part of 'strings.g.dart';

// Path: <root>
typedef TranslationsTr = Translations; // ignore: unused_element
class Translations with BaseTranslations<AppLocale, Translations> {
	/// Returns the current translations of the given [context].
	///
	/// Usage:
	/// final t = Translations.of(context);
	static Translations of(BuildContext context) => InheritedLocaleData.of<AppLocale, Translations>(context).translations;

	/// You can call this constructor and build your own translation instance of this locale.
	/// Constructing via the enum [AppLocale.build] is preferred.
	Translations({Map<String, Node>? overrides, PluralResolver? cardinalResolver, PluralResolver? ordinalResolver, TranslationMetadata<AppLocale, Translations>? meta})
		: assert(overrides == null, 'Set "translation_overrides: true" in order to enable this feature.'),
		  $meta = meta ?? TranslationMetadata(
		    locale: AppLocale.tr,
		    overrides: overrides ?? {},
		    cardinalResolver: cardinalResolver,
		    ordinalResolver: ordinalResolver,
		  ) {
		$meta.setFlatMapFunction(_flatMapFunction);
	}

	/// Metadata for the translations of <tr>.
	@override final TranslationMetadata<AppLocale, Translations> $meta;

	/// Access flat map
	dynamic operator[](String key) => $meta.getTranslation(key);

	late final Translations _root = this; // ignore: unused_field

	Translations $copyWith({TranslationMetadata<AppLocale, Translations>? meta}) => Translations(meta: meta ?? this.$meta);

	// Translations
	late final TranslationsStringsTr strings = TranslationsStringsTr.internal(_root);
}

// Path: strings
class TranslationsStringsTr {
	TranslationsStringsTr.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations
	late final TranslationsStringsGeneralTr general = TranslationsStringsGeneralTr.internal(_root);
	late final TranslationsStringsNavigationTr navigation = TranslationsStringsNavigationTr.internal(_root);
	late final TranslationsStringsAuthTr auth = TranslationsStringsAuthTr.internal(_root);
	late final TranslationsStringsUserTr user = TranslationsStringsUserTr.internal(_root);
	late final TranslationsStringsSocialTr social = TranslationsStringsSocialTr.internal(_root);
	late final TranslationsStringsMediaTr media = TranslationsStringsMediaTr.internal(_root);
	late final TranslationsStringsProfileTr profile = TranslationsStringsProfileTr.internal(_root);
	late final TranslationsStringsNumbersTr numbers = TranslationsStringsNumbersTr.internal(_root);
	late final TranslationsStringsNotificationsTr notifications = TranslationsStringsNotificationsTr.internal(_root);
	late final TranslationsStringsPostTr post = TranslationsStringsPostTr.internal(_root);
	late final TranslationsStringsErrorTr error = TranslationsStringsErrorTr.internal(_root);
}

// Path: strings.general
class TranslationsStringsGeneralTr {
	TranslationsStringsGeneralTr.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// tr: 'Kaydet'
	String get save => 'Kaydet';

	/// tr: 'İptal'
	String get cancel => 'İptal';

	/// tr: 'Bir hata oluştu'
	String get error => 'Bir hata oluştu';

	/// tr: 'Tekrar Dene'
	String get retry => 'Tekrar Dene';

	/// tr: 'Gönder'
	String get send => 'Gönder';

	/// tr: 'Onayla'
	String get confirm => 'Onayla';

	/// tr: 'Veri yok'
	String get no_data => 'Veri yok';

	/// tr: 'Tamam'
	String get ok => 'Tamam';

	late final TranslationsStringsGeneralTimeTr time = TranslationsStringsGeneralTimeTr.internal(_root);
}

// Path: strings.navigation
class TranslationsStringsNavigationTr {
	TranslationsStringsNavigationTr.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// tr: 'Ana Sayfa'
	String get home => 'Ana Sayfa';

	/// tr: 'Keşfet'
	String get explore => 'Keşfet';

	/// tr: 'Oluştur'
	String get create => 'Oluştur';

	/// tr: 'Profil'
	String get profile => 'Profil';

	/// tr: 'Ayarlar'
	String get settings => 'Ayarlar';

	/// tr: 'Bildirimler'
	String get notifications => 'Bildirimler';

	/// tr: 'Mesajlar'
	String get messages => 'Mesajlar';
}

// Path: strings.auth
class TranslationsStringsAuthTr {
	TranslationsStringsAuthTr.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations
	late final TranslationsStringsAuthLoginTr login = TranslationsStringsAuthLoginTr.internal(_root);
	late final TranslationsStringsAuthRegisterTr register = TranslationsStringsAuthRegisterTr.internal(_root);
	late final TranslationsStringsAuthErrorsTr errors = TranslationsStringsAuthErrorsTr.internal(_root);
}

// Path: strings.user
class TranslationsStringsUserTr {
	TranslationsStringsUserTr.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// tr: 'Kullanıcı Adı'
	String get user_name => 'Kullanıcı Adı';

	/// tr: 'Ad'
	String get first_name => 'Ad';

	/// tr: 'Soyad'
	String get last_name => 'Soyad';

	late final TranslationsStringsUserErrorsTr errors = TranslationsStringsUserErrorsTr.internal(_root);

	/// tr: 'Kullanıcı başarıyla engellendi'
	String get block_success => 'Kullanıcı başarıyla engellendi';

	/// tr: 'Rapor başarıyla gönderildi'
	String get report_success => 'Rapor başarıyla gönderildi';

	/// tr: 'Engelle'
	String get block => 'Engelle';

	/// tr: 'Engeli Kaldır'
	String get unblock => 'Engeli Kaldır';

	/// tr: 'Takip Et'
	String get follow => 'Takip Et';

	/// tr: 'Takip Ediliyor'
	String get following => 'Takip Ediliyor';

	/// tr: 'Takip İstekleri'
	String get follow_requests => 'Takip İstekleri';

	/// tr: 'Kabul Et'
	String get accept => 'Kabul Et';

	/// tr: 'Reddet'
	String get reject => 'Reddet';

	/// tr: 'Takipten Çık'
	String get unfollow => 'Takipten Çık';

	/// tr: 'Kullanıcı takipten çıkarıldı'
	String get unfollow_success => 'Kullanıcı takipten çıkarıldı';

	/// tr: 'Kullanıcı takip edildi'
	String get follow_success => 'Kullanıcı takip edildi';

	/// tr: 'Takip isteği gönderildi'
	String get follow_request_sent => 'Takip isteği gönderildi';

	/// tr: 'İstek Gönderildi'
	String get requested => 'İstek Gönderildi';

	/// tr: 'Takipçiler'
	String get followers => 'Takipçiler';

	/// tr: 'Profili Düzenle'
	String get edit_profile => 'Profili Düzenle';

	/// tr: '${name} adlı kullanıcıyı engellemek istediğinize emin misiniz?'
	String block_confirm({required Object name}) => '${name} adlı kullanıcıyı engellemek istediğinize emin misiniz?';

	/// tr: '${name} adlı kullanıcının engelini kaldırmak istediğinize emin misiniz?'
	String unblock_confirm({required Object name}) => '${name} adlı kullanıcının engelini kaldırmak istediğinize emin misiniz?';

	/// tr: 'Bildir'
	String get report => 'Bildir';

	/// tr: 'Bildirme Nedeni'
	String get report_reason => 'Bildirme Nedeni';

	/// tr: 'Bildirme Açıklaması'
	String get report_description => 'Bildirme Açıklaması';

	/// tr: 'Bu kullanıcı engellendi'
	String get user_is_blocked => 'Bu kullanıcı engellendi';

	/// tr: 'Hesabı Sil'
	String get delete_account => 'Hesabı Sil';

	/// tr: 'Hesabınızı silmek istediğinize emin misiniz?'
	String get delete_account_confirmation => 'Hesabınızı silmek istediğinize emin misiniz?';

	/// tr: 'Hesap başarıyla silindi'
	String get delete_account_success => 'Hesap başarıyla silindi';

	/// tr: 'Hesap silinirken hata oluştu'
	String get delete_account_error => 'Hesap silinirken hata oluştu';

	/// tr: 'Kaydedilenler'
	String get bookmarks => 'Kaydedilenler';
}

// Path: strings.social
class TranslationsStringsSocialTr {
	TranslationsStringsSocialTr.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations
	late final TranslationsStringsSocialExploreTr explore = TranslationsStringsSocialExploreTr.internal(_root);
	late final TranslationsStringsSocialFeedTr feed = TranslationsStringsSocialFeedTr.internal(_root);
	late final TranslationsStringsSocialPostTr post = TranslationsStringsSocialPostTr.internal(_root);
}

// Path: strings.media
class TranslationsStringsMediaTr {
	TranslationsStringsMediaTr.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// tr: 'Galeri'
	String get gallery => 'Galeri';

	/// tr: 'Kamera'
	String get camera => 'Kamera';
}

// Path: strings.profile
class TranslationsStringsProfileTr {
	TranslationsStringsProfileTr.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// tr: 'Profili Düzenle'
	String get edit_profile => 'Profili Düzenle';

	/// tr: 'Kaydedilenler'
	String get bookmarks => 'Kaydedilenler';

	/// tr: 'Biyografi'
	String get bio => 'Biyografi';

	/// tr: 'Takipçiler'
	String get followers => 'Takipçiler';

	/// tr: 'Takip Edilen'
	String get following => 'Takip Edilen';

	/// tr: 'Web Sitesi'
	String get web_site => 'Web Sitesi';

	/// tr: 'Henüz kaydedilen yok'
	String get no_bookmarks => 'Henüz kaydedilen yok';

	late final TranslationsStringsProfileSettingsTr settings = TranslationsStringsProfileSettingsTr.internal(_root);

	/// tr: 'Profil başarıyla güncellendi!'
	String get update_success => 'Profil başarıyla güncellendi!';
}

// Path: strings.numbers
class TranslationsStringsNumbersTr {
	TranslationsStringsNumbersTr.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// tr: 'B'
	String get k => 'B';

	/// tr: 'M'
	String get m => 'M';

	/// tr: 'Mr'
	String get b => 'Mr';
}

// Path: strings.notifications
class TranslationsStringsNotificationsTr {
	TranslationsStringsNotificationsTr.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// tr: 'Bildirimler'
	String get title => 'Bildirimler';

	/// tr: 'Henüz bir bildirim yok'
	String get empty => 'Henüz bir bildirim yok';

	/// tr: 'Hepsini okundu işaretle'
	String get mark_all_read => 'Hepsini okundu işaretle';

	late final TranslationsStringsNotificationsTypesTr types = TranslationsStringsNotificationsTypesTr.internal(_root);
}

// Path: strings.post
class TranslationsStringsPostTr {
	TranslationsStringsPostTr.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// tr: 'Gönderi silindi.'
	String get the_post_has_been_deleted => 'Gönderi silindi.';

	/// tr: 'Gönderi tekrarlandı.'
	String get the_post_has_been_reposted => 'Gönderi tekrarlandı.';

	/// tr: 'Gönderi alıntılandı.'
	String get the_post_has_been_quoted => 'Gönderi alıntılandı.';

	/// tr: 'Gönderi raporlandı.'
	String get the_post_has_been_reported => 'Gönderi raporlandı.';

	/// tr: 'Gönderi engellendi.'
	String get the_post_has_been_blocked => 'Gönderi engellendi.';

	/// tr: 'Gönderi engeli kaldırıldı.'
	String get the_post_has_been_unblocked => 'Gönderi engeli kaldırıldı.';

	/// tr: 'Gönderi düzenlendi.'
	String get the_post_has_been_edited => 'Gönderi düzenlendi.';

	/// tr: 'Gönderi paylaşıldı.'
	String get the_post_has_been_shared => 'Gönderi paylaşıldı.';

	/// tr: 'Yeni gönderi'
	String get new_post => 'Yeni gönderi';

	/// tr: 'Ne paylaşmak istiyorsun?'
	String get what_would_you_like_to_share => 'Ne paylaşmak istiyorsun?';

	/// tr: 'Galeri'
	String get gallery => 'Galeri';

	/// tr: 'Kamera'
	String get camera => 'Kamera';

	/// tr: 'Video'
	String get video => 'Video';

	/// tr: 'Düzenle'
	String get edit => 'Düzenle';

	/// tr: 'Gönderi detayı'
	String get detail => 'Gönderi detayı';

	/// tr: 'Oluştur'
	String get create => 'Oluştur';

	/// tr: 'Paylaş'
	String get share => 'Paylaş';

	/// tr: 'Neler oluyor?'
	String get placeholder => 'Neler oluyor?';

	/// tr: 'Gönderi paylaşıldı! 🚀'
	String get success => 'Gönderi paylaşıldı! 🚀';

	/// tr: 'Video dosyası seçildi'
	String get video_selected => 'Video dosyası seçildi';

	late final TranslationsStringsPostPollTr poll = TranslationsStringsPostPollTr.internal(_root);
}

// Path: strings.error
class TranslationsStringsErrorTr {
	TranslationsStringsErrorTr.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// tr: 'Bir şeyler yanlış gitti'
	String get something_went_wrong => 'Bir şeyler yanlış gitti';

	/// tr: 'Lütfen tekrar deneyin'
	String get please_try_again => 'Lütfen tekrar deneyin';

	/// tr: 'İnternet bağlantısı yok'
	String get no_internet_connection => 'İnternet bağlantısı yok';

	/// tr: 'Veri yok'
	String get no_data => 'Veri yok';
}

// Path: strings.general.time
class TranslationsStringsGeneralTimeTr {
	TranslationsStringsGeneralTimeTr.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// tr: 'şimdi'
	String get just_now => 'şimdi';

	/// tr: '${count} dk önce'
	String minutes_ago({required Object count}) => '${count} dk önce';

	/// tr: '${count} saat önce'
	String hours_ago({required Object count}) => '${count} saat önce';

	/// tr: '${count} gün önce'
	String days_ago({required Object count}) => '${count} gün önce';
}

// Path: strings.auth.login
class TranslationsStringsAuthLoginTr {
	TranslationsStringsAuthLoginTr.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// tr: 'Tekrar Hoş Geldiniz'
	String get title => 'Tekrar Hoş Geldiniz';

	/// tr: 'E-postanızı girin'
	String get email_hint => 'E-postanızı girin';

	/// tr: 'Şifrenizi girin'
	String get password_hint => 'Şifrenizi girin';

	/// tr: 'Giriş Yap'
	String get button => 'Giriş Yap';

	/// tr: 'Ad'
	String get first_name => 'Ad';

	/// tr: 'Soyad'
	String get last_name => 'Soyad';

	/// tr: 'Kayıt Ol'
	String get register => 'Kayıt Ol';

	/// tr: 'Şifremi Unuttum?'
	String get forgot_password => 'Şifremi Unuttum?';

	/// tr: 'Veya'
	String get or => 'Veya';

	/// tr: 'Google'
	String get google => 'Google';

	/// tr: 'Kullanıcı Adı'
	String get username => 'Kullanıcı Adı';

	/// tr: 'Google ile giriş yap'
	String get sign_in_with_google => 'Google ile giriş yap';

	/// tr: 'Apple ile giriş yap'
	String get sign_in_with_apple => 'Apple ile giriş yap';
}

// Path: strings.auth.register
class TranslationsStringsAuthRegisterTr {
	TranslationsStringsAuthRegisterTr.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// tr: 'Hesap Oluştur'
	String get title => 'Hesap Oluştur';

	/// tr: 'Kayıt Ol'
	String get button => 'Kayıt Ol';

	/// tr: 'Hesap Oluştur'
	String get create_account => 'Hesap Oluştur';

	/// tr: 'Ad'
	String get first_name => 'Ad';

	/// tr: 'Soyad'
	String get last_name => 'Soyad';

	/// tr: 'E-postanızı girin'
	String get email_hint => 'E-postanızı girin';

	/// tr: 'Şifrenizi girin'
	String get password_hint => 'Şifrenizi girin';

	/// tr: 'Şifrenizi onaylayın'
	String get confirm_password_hint => 'Şifrenizi onaylayın';

	/// tr: 'Giriş Yap'
	String get login => 'Giriş Yap';

	/// tr: 'Veya'
	String get or => 'Veya';

	/// tr: 'Google'
	String get google => 'Google';

	/// tr: 'Apple'
	String get apple => 'Apple';

	/// tr: 'Kullanıcı Adı'
	String get username => 'Kullanıcı Adı';

	/// tr: 'Google ile giriş yap'
	String get sign_in_with_google => 'Google ile giriş yap';

	/// tr: 'Apple ile giriş yap'
	String get sign_in_with_apple => 'Apple ile giriş yap';

	/// tr: 'Şartlar ve Koşullar'
	String get terms_and_conditions => 'Şartlar ve Koşullar';

	/// tr: 'Gizlilik Politikası'
	String get privacy_policy => 'Gizlilik Politikası';

	/// tr: 'Zaten bir hesabınız var mı?'
	String get already_have_account => 'Zaten bir hesabınız var mı?';

	/// tr: 'Şifre en az 6 karakter olmalıdır'
	String get password_min_length => 'Şifre en az 6 karakter olmalıdır';

	/// tr: 'Şifre Tekrar'
	String get password_again => 'Şifre Tekrar';

	/// tr: 'Şifreler eşleşmiyor'
	String get passwords_do_not_match => 'Şifreler eşleşmiyor';

	/// tr: 'Kullanıcı adı en az 3 karakter olmalıdır'
	String get username_min_length => 'Kullanıcı adı en az 3 karakter olmalıdır';

	/// tr: 'Kullanıcı adı boşluk içeremez'
	String get username_no_spaces => 'Kullanıcı adı boşluk içeremez';

	/// tr: 'Kullanıcı adı alınmış'
	String get username_taken => 'Kullanıcı adı alınmış';

	/// tr: 'Sosyal giriş başarısız'
	String get social_login_failed => 'Sosyal giriş başarısız';

	/// tr: 'Bu alan zorunludur'
	String get required_field => 'Bu alan zorunludur';

	/// tr: 'Geçersiz e-posta adresi'
	String get invalid_email => 'Geçersiz e-posta adresi';

	/// tr: 'Kullanıcı bulunamadı'
	String get user_not_found => 'Kullanıcı bulunamadı';

	/// tr: 'Yanlış şifre'
	String get wrong_password => 'Yanlış şifre';
}

// Path: strings.auth.errors
class TranslationsStringsAuthErrorsTr {
	TranslationsStringsAuthErrorsTr.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// tr: 'Kullanıcı bulunamadı.'
	String get user_not_found => 'Kullanıcı bulunamadı.';

	/// tr: 'Şifre yanlış.'
	String get wrong_password => 'Şifre yanlış.';

	/// tr: 'Bu alan zorunludur'
	String get required_field => 'Bu alan zorunludur';

	/// tr: 'Geçersiz e-posta adresi'
	String get invalid_email => 'Geçersiz e-posta adresi';

	/// tr: 'Şifre çok kısa'
	String get short_password => 'Şifre çok kısa';

	/// tr: 'Kullanıcı adı en az 3 karakter olmalıdır'
	String get username_min_length => 'Kullanıcı adı en az 3 karakter olmalıdır';

	/// tr: 'Kullanıcı adı boşluk içeremez'
	String get username_no_spaces => 'Kullanıcı adı boşluk içeremez';

	/// tr: 'Kullanıcı adı alınmış'
	String get username_taken => 'Kullanıcı adı alınmış';

	/// tr: 'Sosyal giriş başarısız'
	String get social_login_failed => 'Sosyal giriş başarısız';
}

// Path: strings.user.errors
class TranslationsStringsUserErrorsTr {
	TranslationsStringsUserErrorsTr.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// tr: 'Profil güncellenemedi'
	String get update_failed => 'Profil güncellenemedi';

	/// tr: 'Resim yüklenemedi'
	String get image_upload_failed => 'Resim yüklenemedi';
}

// Path: strings.social.explore
class TranslationsStringsSocialExploreTr {
	TranslationsStringsSocialExploreTr.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// tr: 'Keşfet'
	String get title => 'Keşfet';
}

// Path: strings.social.feed
class TranslationsStringsSocialFeedTr {
	TranslationsStringsSocialFeedTr.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// tr: 'Henüz gönderi yok. İlk paylaşan sen ol!'
	String get empty => 'Henüz gönderi yok. İlk paylaşan sen ol!';
}

// Path: strings.social.post
class TranslationsStringsSocialPostTr {
	TranslationsStringsSocialPostTr.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// tr: '${count} beğeni'
	String likes({required Object count}) => '${count} beğeni';

	/// tr: '${count} yorum'
	String comments({required Object count}) => '${count} yorum';

	/// tr: 'Gönderi detayı'
	String get detail_title => 'Gönderi detayı';

	late final TranslationsStringsSocialPostActionsTr actions = TranslationsStringsSocialPostActionsTr.internal(_root);
}

// Path: strings.profile.settings
class TranslationsStringsProfileSettingsTr {
	TranslationsStringsProfileSettingsTr.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// tr: 'Ayarlar'
	String get title => 'Ayarlar';

	/// tr: 'Karanlık Mod'
	String get dark_mode => 'Karanlık Mod';

	/// tr: 'Dil'
	String get language => 'Dil';

	/// tr: 'Çıkış Yap'
	String get logout => 'Çıkış Yap';

	/// tr: 'Hesabı Sil'
	String get delete_account => 'Hesabı Sil';

	/// tr: 'Hesabınızı silmek istediğinize emin misiniz?'
	String get delete_account_confirmation => 'Hesabınızı silmek istediğinize emin misiniz?';
}

// Path: strings.notifications.types
class TranslationsStringsNotificationsTypesTr {
	TranslationsStringsNotificationsTypesTr.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// tr: 'gönderini beğendi.'
	String get like => 'gönderini beğendi.';

	/// tr: 'gönderine yorum yaptı:'
	String get comment => 'gönderine yorum yaptı:';

	/// tr: 'seni takip etmeye başladı.'
	String get follow => 'seni takip etmeye başladı.';

	/// tr: 'Sistem bildirimi'
	String get system => 'Sistem bildirimi';
}

// Path: strings.post.poll
class TranslationsStringsPostPollTr {
	TranslationsStringsPostPollTr.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// tr: 'Anket'
	String get poll => 'Anket';

	/// tr: 'Anket sorusu sor...'
	String get question_hint => 'Anket sorusu sor...';

	/// tr: '@. Seçenek'
	String get option_hint => '@. Seçenek';

	/// tr: 'Seçenek Ekle'
	String get add_option => 'Seçenek Ekle';

	/// tr: 'Anketi Kaldır'
	String get remove_poll => 'Anketi Kaldır';

	/// tr: 'Seçeneği Sil'
	String get remove_option => 'Seçeneği Sil';

	/// tr: 'Soru'
	String get question => 'Soru';

	/// tr: 'Seçenekler'
	String get options => 'Seçenekler';

	/// tr: 'Süre'
	String get duration => 'Süre';

	/// tr: 'Anket Süresi'
	String get poll_duration => 'Anket Süresi';

	/// tr: 'Dakika'
	String get minutes => 'Dakika';

	/// tr: 'Saat'
	String get hours => 'Saat';

	/// tr: 'Gün'
	String get days => 'Gün';

	/// tr: 'Toplam dakika'
	String get total_minutes => 'Toplam dakika';

	/// tr: 'Toplam saat'
	String get total_hours => 'Toplam saat';

	/// tr: 'Toplam gün'
	String get total_days => 'Toplam gün';

	/// tr: 'Soru zorunludur'
	String get question_required => 'Soru zorunludur';

	/// tr: 'En az iki seçenek gereklidir'
	String get options_required => 'En az iki seçenek gereklidir';

	/// tr: 'Süre zorunludur'
	String get duration_required => 'Süre zorunludur';

	/// tr: 'Anket oluşturuldu'
	String get poll_created => 'Anket oluşturuldu';

	/// tr: 'Anket güncellendi'
	String get poll_updated => 'Anket güncellendi';

	/// tr: 'Anket silindi'
	String get poll_deleted => 'Anket silindi';

	/// tr: 'Anket oluşturulamadı'
	String get poll_error => 'Anket oluşturulamadı';

	/// tr: 'Anket güncellenemedi'
	String get poll_updated_error => 'Anket güncellenemedi';

	/// tr: 'Anket silinemedi'
	String get poll_deleted_error => 'Anket silinemedi';
}

// Path: strings.social.post.actions
class TranslationsStringsSocialPostActionsTr {
	TranslationsStringsSocialPostActionsTr.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// tr: 'Metni kopyala'
	String get copy_text => 'Metni kopyala';

	/// tr: 'Bildir'
	String get report => 'Bildir';

	/// tr: 'Sil'
	String get delete => 'Sil';

	/// tr: 'Yeniden Gönder'
	String get repost => 'Yeniden Gönder';

	/// tr: 'Alıntıla'
	String get quote => 'Alıntıla';

	/// tr: 'Gönderi bildirildi.'
	String get reported => 'Gönderi bildirildi.';

	/// tr: 'Gönderi silindi.'
	String get deleted => 'Gönderi silindi.';

	/// tr: 'Yeniden gönderildi.'
	String get reposted => 'Yeniden gönderildi.';
}

/// The flat map containing all translations for locale <tr>.
/// Only for edge cases! For simple maps, use the map function of this library.
///
/// The Dart AOT compiler has issues with very large switch statements,
/// so the map is split into smaller functions (512 entries each).
extension on Translations {
	dynamic _flatMapFunction(String path) {
		return switch (path) {
			'strings.general.save' => 'Kaydet',
			'strings.general.cancel' => 'İptal',
			'strings.general.error' => 'Bir hata oluştu',
			'strings.general.retry' => 'Tekrar Dene',
			'strings.general.send' => 'Gönder',
			'strings.general.confirm' => 'Onayla',
			'strings.general.no_data' => 'Veri yok',
			'strings.general.ok' => 'Tamam',
			'strings.general.time.just_now' => 'şimdi',
			'strings.general.time.minutes_ago' => ({required Object count}) => '${count} dk önce',
			'strings.general.time.hours_ago' => ({required Object count}) => '${count} saat önce',
			'strings.general.time.days_ago' => ({required Object count}) => '${count} gün önce',
			'strings.navigation.home' => 'Ana Sayfa',
			'strings.navigation.explore' => 'Keşfet',
			'strings.navigation.create' => 'Oluştur',
			'strings.navigation.profile' => 'Profil',
			'strings.navigation.settings' => 'Ayarlar',
			'strings.navigation.notifications' => 'Bildirimler',
			'strings.navigation.messages' => 'Mesajlar',
			'strings.auth.login.title' => 'Tekrar Hoş Geldiniz',
			'strings.auth.login.email_hint' => 'E-postanızı girin',
			'strings.auth.login.password_hint' => 'Şifrenizi girin',
			'strings.auth.login.button' => 'Giriş Yap',
			'strings.auth.login.first_name' => 'Ad',
			'strings.auth.login.last_name' => 'Soyad',
			'strings.auth.login.register' => 'Kayıt Ol',
			'strings.auth.login.forgot_password' => 'Şifremi Unuttum?',
			'strings.auth.login.or' => 'Veya',
			'strings.auth.login.google' => 'Google',
			'strings.auth.login.username' => 'Kullanıcı Adı',
			'strings.auth.login.sign_in_with_google' => 'Google ile giriş yap',
			'strings.auth.login.sign_in_with_apple' => 'Apple ile giriş yap',
			'strings.auth.register.title' => 'Hesap Oluştur',
			'strings.auth.register.button' => 'Kayıt Ol',
			'strings.auth.register.create_account' => 'Hesap Oluştur',
			'strings.auth.register.first_name' => 'Ad',
			'strings.auth.register.last_name' => 'Soyad',
			'strings.auth.register.email_hint' => 'E-postanızı girin',
			'strings.auth.register.password_hint' => 'Şifrenizi girin',
			'strings.auth.register.confirm_password_hint' => 'Şifrenizi onaylayın',
			'strings.auth.register.login' => 'Giriş Yap',
			'strings.auth.register.or' => 'Veya',
			'strings.auth.register.google' => 'Google',
			'strings.auth.register.apple' => 'Apple',
			'strings.auth.register.username' => 'Kullanıcı Adı',
			'strings.auth.register.sign_in_with_google' => 'Google ile giriş yap',
			'strings.auth.register.sign_in_with_apple' => 'Apple ile giriş yap',
			'strings.auth.register.terms_and_conditions' => 'Şartlar ve Koşullar',
			'strings.auth.register.privacy_policy' => 'Gizlilik Politikası',
			'strings.auth.register.already_have_account' => 'Zaten bir hesabınız var mı?',
			'strings.auth.register.password_min_length' => 'Şifre en az 6 karakter olmalıdır',
			'strings.auth.register.password_again' => 'Şifre Tekrar',
			'strings.auth.register.passwords_do_not_match' => 'Şifreler eşleşmiyor',
			'strings.auth.register.username_min_length' => 'Kullanıcı adı en az 3 karakter olmalıdır',
			'strings.auth.register.username_no_spaces' => 'Kullanıcı adı boşluk içeremez',
			'strings.auth.register.username_taken' => 'Kullanıcı adı alınmış',
			'strings.auth.register.social_login_failed' => 'Sosyal giriş başarısız',
			'strings.auth.register.required_field' => 'Bu alan zorunludur',
			'strings.auth.register.invalid_email' => 'Geçersiz e-posta adresi',
			'strings.auth.register.user_not_found' => 'Kullanıcı bulunamadı',
			'strings.auth.register.wrong_password' => 'Yanlış şifre',
			'strings.auth.errors.user_not_found' => 'Kullanıcı bulunamadı.',
			'strings.auth.errors.wrong_password' => 'Şifre yanlış.',
			'strings.auth.errors.required_field' => 'Bu alan zorunludur',
			'strings.auth.errors.invalid_email' => 'Geçersiz e-posta adresi',
			'strings.auth.errors.short_password' => 'Şifre çok kısa',
			'strings.auth.errors.username_min_length' => 'Kullanıcı adı en az 3 karakter olmalıdır',
			'strings.auth.errors.username_no_spaces' => 'Kullanıcı adı boşluk içeremez',
			'strings.auth.errors.username_taken' => 'Kullanıcı adı alınmış',
			'strings.auth.errors.social_login_failed' => 'Sosyal giriş başarısız',
			'strings.user.user_name' => 'Kullanıcı Adı',
			'strings.user.first_name' => 'Ad',
			'strings.user.last_name' => 'Soyad',
			'strings.user.errors.update_failed' => 'Profil güncellenemedi',
			'strings.user.errors.image_upload_failed' => 'Resim yüklenemedi',
			'strings.user.block_success' => 'Kullanıcı başarıyla engellendi',
			'strings.user.report_success' => 'Rapor başarıyla gönderildi',
			'strings.user.block' => 'Engelle',
			'strings.user.unblock' => 'Engeli Kaldır',
			'strings.user.follow' => 'Takip Et',
			'strings.user.following' => 'Takip Ediliyor',
			'strings.user.follow_requests' => 'Takip İstekleri',
			'strings.user.accept' => 'Kabul Et',
			'strings.user.reject' => 'Reddet',
			'strings.user.unfollow' => 'Takipten Çık',
			'strings.user.unfollow_success' => 'Kullanıcı takipten çıkarıldı',
			'strings.user.follow_success' => 'Kullanıcı takip edildi',
			'strings.user.follow_request_sent' => 'Takip isteği gönderildi',
			'strings.user.requested' => 'İstek Gönderildi',
			'strings.user.followers' => 'Takipçiler',
			'strings.user.edit_profile' => 'Profili Düzenle',
			'strings.user.block_confirm' => ({required Object name}) => '${name} adlı kullanıcıyı engellemek istediğinize emin misiniz?',
			'strings.user.unblock_confirm' => ({required Object name}) => '${name} adlı kullanıcının engelini kaldırmak istediğinize emin misiniz?',
			'strings.user.report' => 'Bildir',
			'strings.user.report_reason' => 'Bildirme Nedeni',
			'strings.user.report_description' => 'Bildirme Açıklaması',
			'strings.user.user_is_blocked' => 'Bu kullanıcı engellendi',
			'strings.user.delete_account' => 'Hesabı Sil',
			'strings.user.delete_account_confirmation' => 'Hesabınızı silmek istediğinize emin misiniz?',
			'strings.user.delete_account_success' => 'Hesap başarıyla silindi',
			'strings.user.delete_account_error' => 'Hesap silinirken hata oluştu',
			'strings.user.bookmarks' => 'Kaydedilenler',
			'strings.social.explore.title' => 'Keşfet',
			'strings.social.feed.empty' => 'Henüz gönderi yok. İlk paylaşan sen ol!',
			'strings.social.post.likes' => ({required Object count}) => '${count} beğeni',
			'strings.social.post.comments' => ({required Object count}) => '${count} yorum',
			'strings.social.post.detail_title' => 'Gönderi detayı',
			'strings.social.post.actions.copy_text' => 'Metni kopyala',
			'strings.social.post.actions.report' => 'Bildir',
			'strings.social.post.actions.delete' => 'Sil',
			'strings.social.post.actions.repost' => 'Yeniden Gönder',
			'strings.social.post.actions.quote' => 'Alıntıla',
			'strings.social.post.actions.reported' => 'Gönderi bildirildi.',
			'strings.social.post.actions.deleted' => 'Gönderi silindi.',
			'strings.social.post.actions.reposted' => 'Yeniden gönderildi.',
			'strings.media.gallery' => 'Galeri',
			'strings.media.camera' => 'Kamera',
			'strings.profile.edit_profile' => 'Profili Düzenle',
			'strings.profile.bookmarks' => 'Kaydedilenler',
			'strings.profile.bio' => 'Biyografi',
			'strings.profile.followers' => 'Takipçiler',
			'strings.profile.following' => 'Takip Edilen',
			'strings.profile.web_site' => 'Web Sitesi',
			'strings.profile.no_bookmarks' => 'Henüz kaydedilen yok',
			'strings.profile.settings.title' => 'Ayarlar',
			'strings.profile.settings.dark_mode' => 'Karanlık Mod',
			'strings.profile.settings.language' => 'Dil',
			'strings.profile.settings.logout' => 'Çıkış Yap',
			'strings.profile.settings.delete_account' => 'Hesabı Sil',
			'strings.profile.settings.delete_account_confirmation' => 'Hesabınızı silmek istediğinize emin misiniz?',
			'strings.profile.update_success' => 'Profil başarıyla güncellendi!',
			'strings.numbers.k' => 'B',
			'strings.numbers.m' => 'M',
			'strings.numbers.b' => 'Mr',
			'strings.notifications.title' => 'Bildirimler',
			'strings.notifications.empty' => 'Henüz bir bildirim yok',
			'strings.notifications.mark_all_read' => 'Hepsini okundu işaretle',
			'strings.notifications.types.like' => 'gönderini beğendi.',
			'strings.notifications.types.comment' => 'gönderine yorum yaptı:',
			'strings.notifications.types.follow' => 'seni takip etmeye başladı.',
			'strings.notifications.types.system' => 'Sistem bildirimi',
			'strings.post.the_post_has_been_deleted' => 'Gönderi silindi.',
			'strings.post.the_post_has_been_reposted' => 'Gönderi tekrarlandı.',
			'strings.post.the_post_has_been_quoted' => 'Gönderi alıntılandı.',
			'strings.post.the_post_has_been_reported' => 'Gönderi raporlandı.',
			'strings.post.the_post_has_been_blocked' => 'Gönderi engellendi.',
			'strings.post.the_post_has_been_unblocked' => 'Gönderi engeli kaldırıldı.',
			'strings.post.the_post_has_been_edited' => 'Gönderi düzenlendi.',
			'strings.post.the_post_has_been_shared' => 'Gönderi paylaşıldı.',
			'strings.post.new_post' => 'Yeni gönderi',
			'strings.post.what_would_you_like_to_share' => 'Ne paylaşmak istiyorsun?',
			'strings.post.gallery' => 'Galeri',
			'strings.post.camera' => 'Kamera',
			'strings.post.video' => 'Video',
			'strings.post.edit' => 'Düzenle',
			'strings.post.detail' => 'Gönderi detayı',
			'strings.post.create' => 'Oluştur',
			'strings.post.share' => 'Paylaş',
			'strings.post.placeholder' => 'Neler oluyor?',
			'strings.post.success' => 'Gönderi paylaşıldı! 🚀',
			'strings.post.video_selected' => 'Video dosyası seçildi',
			'strings.post.poll.poll' => 'Anket',
			'strings.post.poll.question_hint' => 'Anket sorusu sor...',
			'strings.post.poll.option_hint' => '@. Seçenek',
			'strings.post.poll.add_option' => 'Seçenek Ekle',
			'strings.post.poll.remove_poll' => 'Anketi Kaldır',
			'strings.post.poll.remove_option' => 'Seçeneği Sil',
			'strings.post.poll.question' => 'Soru',
			'strings.post.poll.options' => 'Seçenekler',
			'strings.post.poll.duration' => 'Süre',
			'strings.post.poll.poll_duration' => 'Anket Süresi',
			'strings.post.poll.minutes' => 'Dakika',
			'strings.post.poll.hours' => 'Saat',
			'strings.post.poll.days' => 'Gün',
			'strings.post.poll.total_minutes' => 'Toplam dakika',
			'strings.post.poll.total_hours' => 'Toplam saat',
			'strings.post.poll.total_days' => 'Toplam gün',
			'strings.post.poll.question_required' => 'Soru zorunludur',
			'strings.post.poll.options_required' => 'En az iki seçenek gereklidir',
			'strings.post.poll.duration_required' => 'Süre zorunludur',
			'strings.post.poll.poll_created' => 'Anket oluşturuldu',
			'strings.post.poll.poll_updated' => 'Anket güncellendi',
			'strings.post.poll.poll_deleted' => 'Anket silindi',
			'strings.post.poll.poll_error' => 'Anket oluşturulamadı',
			'strings.post.poll.poll_updated_error' => 'Anket güncellenemedi',
			'strings.post.poll.poll_deleted_error' => 'Anket silinemedi',
			'strings.error.something_went_wrong' => 'Bir şeyler yanlış gitti',
			'strings.error.please_try_again' => 'Lütfen tekrar deneyin',
			'strings.error.no_internet_connection' => 'İnternet bağlantısı yok',
			'strings.error.no_data' => 'Veri yok',
			_ => null,
		};
	}
}
