import 'package:flutter/material.dart';

class AppLocalizations {
  AppLocalizations(this.locale);

  final Locale locale;

  static AppLocalizations? of(BuildContext context) =>
      Localizations.of<AppLocalizations>(context, AppLocalizations);

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  static const List<Locale> supportedLocales = [Locale('tr'), Locale('en')];

  static const Map<String, Map<String, String>> _values = {
    'tr': {
      'appTitle': 'Güvenli Notlar',
      'loginTitle': 'VaultNote',
      'loginSubtitle': 'Notların, senin alanın.',
      'email': 'E-posta',
      'phone': 'Telefon',
      'password': 'Şifre',
      'login': 'Giriş Yap',
      'biometricLogin': 'Biyometrik ile Giriş',
      'biometricEnable': 'Biyometrik girişi aç',
      'biometricDisable': 'Biyometrik girişi kapat',
      'biometricEnabledMsg': 'Biyometrik giriş açıldı',
      'biometricDisabledMsg': 'Biyometrik giriş kapatıldı',
      'noAccount': 'Hesabın yok mu? Kayıt ol',
      'register': 'Kayıt Ol',
      'registerTitle': 'Hesap oluştur',
      'registerSubtitle': 'Sadece birkaç saniye sürer',
      'myNotes': 'Notlarım',
      'logout': 'Çıkış',
      'offlineMode': 'Çevrimdışı mod',
      'noNotes': 'Henüz not yok.\n+ düğmesiyle ekleyin.',
      'newNote': 'Yeni Not',
      'editNote': 'Notu Düzenle',
      'noteTitle': 'Başlık',
      'noteContent': 'Yazmaya başla...',
      'addImage': 'Görsel ekle',
      'fromGallery': 'Galeriden seç',
      'fromCamera': 'Fotoğraf çek',
      'styleNormal': 'Normal',
      'styleHeading': 'Başlık',
      'styleHighlight': 'Vurgu',
      'sizeLabel': 'Boyut',
      'sizeSmall': 'Küçük',
      'sizeMedium': 'Orta',
      'sizeFull': 'Tam',
      'addFile': 'Dosya',
      'recordAudio': 'Ses',
      'recording': 'Kaydediliyor…',
      'audioLabel': 'Ses kaydı',
      'micDenied': 'Mikrofon izni gerekli',
      'fileOpenFail': 'Dosya açılamadı',
      'aiImprove': 'AI ile düzenle',
      'aiWorking': 'AI çalışıyor...',
      'delete': 'Sil',
      'deleteNoteTitle': 'Notu sil',
      'deleteNoteBody': 'Bu not silinsin mi?',
      'cancel': 'İptal',
      'save': 'Kaydet',
      'invalidEmail': 'Geçerli bir e-posta girin',
      'invalidPhone': 'Geçerli bir telefon girin',
      'passwordTooShort': 'En az 6 karakter',
      'errEmailTaken': 'Bu e-posta ile zaten bir hesap var.',
      'errUserNotFound': 'Kullanıcı bulunamadı.',
      'errWrongPassword': 'E-posta veya şifre hatalı.',
      'errBiometricNoUser': 'Önce e-posta ve şifre ile giriş yapmalısınız.',
      'errBiometricFailed': 'Biyometrik doğrulama başarısız.',
      'errNoCreds': 'Önce e-posta ve şifreyle giriş yap.',
      'errWeakPassword': 'Şifre çok zayıf (en az 6 karakter).',
      'errNetwork': 'İnternet bağlantısı yok.',
      'errTooMany': 'Çok fazla deneme. Lütfen sonra tekrar deneyin.',
      'errGeneric': 'Bir hata oluştu. Tekrar deneyin.',
      'verifyEmailBody':
          'Hesabın oluşturuldu. E-postana gönderdiğimiz bağlantıya tıklayarak adresini doğrula.',
      'unlockTitle': 'VaultNote kilitli',
      'unlockButton': 'Face ID ile aç',
      'forgotPassword': 'Şifremi unuttum?',
      'resetSent': 'Şifre sıfırlama e-postası gönderildi. Gelen kutunu kontrol et.',
      'enterEmailFirst': 'Önce e-posta adresini gir.',
      'settings': 'Ayarlar',
      'appearance': 'Görünüm',
      'themeLight': 'Açık',
      'themeDark': 'Koyu',
      'themeSystem': 'Sistem',
      'language': 'Dil',
      'security': 'Güvenlik',
      'account': 'Hesap',
      'biometricLock': 'Biyometrik kilit',
      'biometricLockDesc': 'Uygulamayı açarken Face ID iste.',
      'biometricUnavailable': 'Bu cihazda biyometrik kullanılamıyor.',
      'searchHint': 'Başlık veya içerikte ara...',
      'noSearchResults': 'Sonuç bulunamadı.',
      'categoryHint': 'Kategori (isteğe bağlı)',
      'notesTab': 'Notlar',
      'categoriesTab': 'Kategoriler',
      'uncategorized': 'Kategorisiz',
      'noCategories': 'Henüz kategori yok.',
      'checklistItem': 'Madde',
      'moveToTrashTitle': 'Çöp kutusuna taşı',
      'moveToTrashBody':
          'Bu not çöp kutusuna taşınacak. 30 gün içinde geri alabilirsin.',
      'deleteCategoryTitle': 'Kategoriyi sil',
      'deleteCategoryBody': 'Bu kategoriye ait notlar da silinsin mi?',
      'deleteCategoryKeepNotes': 'Notlar kalsın',
      'deleteCategoryWithNotes': 'Notları da sil',
      'trash': 'Çöp Kutusu',
      'trashSubtitle': 'Silinenler 30 gün saklanır',
      'trashEmpty': 'Çöp kutusu boş.',
      'trashHint': 'Silinen notlar 30 gün sonra kalıcı olarak silinir.',
      'emptyTrash': 'Çöp kutusunu boşalt',
      'emptyTrashBody':
          'Çöp kutusundaki tüm notlar kalıcı olarak silinecek. Bu işlem geri alınamaz.',
      'restore': 'Geri al',
      'deleteForever': 'Kalıcı sil',
      'deleteForeverTitle': 'Kalıcı sil',
      'deleteForeverBody':
          'Bu not kalıcı olarak silinecek. Bu işlem geri alınamaz.',
      'daysLeftPrefix': 'Kalan süre:',
      'daysLeftSuffix': 'gün',
      'selectedSuffix': 'seçildi',
      'selectAll': 'Hepsini seç',
      'deleteSelectedTitle': 'Seçilenleri sil',
      'deleteSelectedBody': 'Seçili notlar çöp kutusuna taşınacak.',
      'verifyTitle': 'E-postanı doğrula',
      'verifySubtitle': 'Gönderilen 6 haneli kodu gir:',
      'smsTitle': 'SMS doğrulama',
      'smsSubtitle': 'Telefonuna gönderilen 6 haneli kodu gir:',
      'verify': 'Doğrula',
      'resendCode': 'Kodu tekrar gönder',
      'codeResent': 'Yeni kod gönderildi.',
      'demoCodeHint': 'Demo modu — kodun',
      'accountExistsTitle': 'Hesabın zaten var',
      'accountExistsBody':
          'Bu e-posta ile zaten kayıtlısın. Lütfen giriş yap.',
      'goToLogin': 'Giriş Yap',
      'errWrongCode': 'Kod hatalı.',
      'errMailFailed': 'Doğrulama kodu gönderilemedi.',
      'errSmsFailed': 'SMS kodu gönderilemedi.',
      'errSessionExpired': 'Süre doldu, lütfen tekrar dene.',
    },
    'en': {
      'appTitle': 'Secure Notes',
      'loginTitle': 'VaultNote',
      'loginSubtitle': 'Your notes. Your space.',
      'email': 'Email',
      'phone': 'Phone',
      'password': 'Password',
      'login': 'Log In',
      'biometricLogin': 'Sign in with biometrics',
      'biometricEnable': 'Enable biometric login',
      'biometricDisable': 'Disable biometric login',
      'biometricEnabledMsg': 'Biometric login enabled',
      'biometricDisabledMsg': 'Biometric login disabled',
      'noAccount': "Don't have an account? Sign up",
      'register': 'Sign Up',
      'registerTitle': 'Create account',
      'registerSubtitle': 'It only takes a few seconds',
      'myNotes': 'My Notes',
      'logout': 'Log out',
      'offlineMode': 'Offline mode',
      'noNotes': 'No notes yet.\nAdd one with the + button.',
      'newNote': 'New Note',
      'editNote': 'Edit Note',
      'noteTitle': 'Title',
      'noteContent': 'Start writing...',
      'addImage': 'Add image',
      'fromGallery': 'Choose from gallery',
      'fromCamera': 'Take a photo',
      'styleNormal': 'Normal',
      'styleHeading': 'Heading',
      'styleHighlight': 'Highlight',
      'sizeLabel': 'Size',
      'sizeSmall': 'Small',
      'sizeMedium': 'Medium',
      'sizeFull': 'Full',
      'addFile': 'File',
      'recordAudio': 'Audio',
      'recording': 'Recording…',
      'audioLabel': 'Voice note',
      'micDenied': 'Microphone permission needed',
      'fileOpenFail': 'Could not open file',
      'aiImprove': 'Improve with AI',
      'aiWorking': 'AI is working...',
      'delete': 'Delete',
      'deleteNoteTitle': 'Delete note',
      'deleteNoteBody': 'Delete this note?',
      'cancel': 'Cancel',
      'save': 'Save',
      'invalidEmail': 'Enter a valid email',
      'invalidPhone': 'Enter a valid phone number',
      'passwordTooShort': 'At least 6 characters',
      'errEmailTaken': 'An account with this email already exists.',
      'errUserNotFound': 'User not found.',
      'errWrongPassword': 'Wrong email or password.',
      'errBiometricNoUser': 'Please sign in with email and password first.',
      'errBiometricFailed': 'Biometric authentication failed.',
      'errNoCreds': 'Sign in with email and password first.',
      'errWeakPassword': 'Password too weak (min 6 characters).',
      'errNetwork': 'No internet connection.',
      'errTooMany': 'Too many attempts. Please try again later.',
      'errGeneric': 'Something went wrong. Please try again.',
      'verifyEmailBody':
          'Your account was created. Tap the link we emailed you to verify your address.',
      'unlockTitle': 'VaultNote is locked',
      'unlockButton': 'Unlock with Face ID',
      'forgotPassword': 'Forgot password?',
      'resetSent': 'Password reset email sent. Check your inbox.',
      'enterEmailFirst': 'Enter your email first.',
      'settings': 'Settings',
      'appearance': 'Appearance',
      'themeLight': 'Light',
      'themeDark': 'Dark',
      'themeSystem': 'System',
      'language': 'Language',
      'security': 'Security',
      'account': 'Account',
      'biometricLock': 'Biometric lock',
      'biometricLockDesc': 'Require Face ID when opening the app.',
      'biometricUnavailable': 'Biometric is not available on this device.',
      'searchHint': 'Search title or content...',
      'noSearchResults': 'No results found.',
      'categoryHint': 'Category (optional)',
      'notesTab': 'Notes',
      'categoriesTab': 'Categories',
      'uncategorized': 'Uncategorized',
      'noCategories': 'No categories yet.',
      'checklistItem': 'Item',
      'moveToTrashTitle': 'Move to trash',
      'moveToTrashBody':
          'This note will be moved to trash. You can restore it within 30 days.',
      'deleteCategoryTitle': 'Delete category',
      'deleteCategoryBody': 'Should the notes in this category be deleted as well?',
      'deleteCategoryKeepNotes': 'Keep notes',
      'deleteCategoryWithNotes': 'Delete notes too',
      'trash': 'Trash',
      'trashSubtitle': 'Deleted items are kept for 30 days',
      'trashEmpty': 'Trash is empty.',
      'trashHint': 'Deleted notes are permanently removed after 30 days.',
      'emptyTrash': 'Empty trash',
      'emptyTrashBody':
          'All notes in trash will be permanently deleted. This cannot be undone.',
      'restore': 'Restore',
      'deleteForever': 'Delete forever',
      'deleteForeverTitle': 'Delete forever',
      'deleteForeverBody':
          'This note will be permanently deleted. This cannot be undone.',
      'daysLeftPrefix': 'Time left:',
      'daysLeftSuffix': 'days',
      'selectedSuffix': 'selected',
      'selectAll': 'Select all',
      'deleteSelectedTitle': 'Delete selected',
      'deleteSelectedBody': 'Selected notes will be moved to trash.',
      'verifyTitle': 'Verify your email',
      'verifySubtitle': 'Enter the 6-digit code sent to:',
      'smsTitle': 'SMS verification',
      'smsSubtitle': 'Enter the 6-digit code sent to your phone:',
      'verify': 'Verify',
      'resendCode': 'Resend code',
      'codeResent': 'A new code has been sent.',
      'demoCodeHint': 'Demo mode — your code',
      'accountExistsTitle': 'Account already exists',
      'accountExistsBody':
          "You're already registered with this email. Please log in.",
      'goToLogin': 'Log In',
      'errWrongCode': 'Wrong code.',
      'errMailFailed': 'Could not send the verification code.',
      'errSmsFailed': 'Could not send the SMS code.',
      'errSessionExpired': 'Session expired, please try again.',
    },
  };

//çevirileri bulan satır
  String _t(String key) =>
      _values[locale.languageCode]?[key] ?? _values['en']![key] ?? key;

  String get appTitle => _t('appTitle');
  String get loginTitle => _t('loginTitle');
  String get loginSubtitle => _t('loginSubtitle');
  String get email => _t('email');
  String get phone => _t('phone');
  String get password => _t('password');
  String get login => _t('login');
  String get biometricLogin => _t('biometricLogin');
  String get biometricEnable => _t('biometricEnable');
  String get biometricDisable => _t('biometricDisable');
  String get biometricEnabledMsg => _t('biometricEnabledMsg');
  String get biometricDisabledMsg => _t('biometricDisabledMsg');
  String get noAccount => _t('noAccount');
  String get register => _t('register');
  String get registerTitle => _t('registerTitle');
  String get registerSubtitle => _t('registerSubtitle');
  String get myNotes => _t('myNotes');
  String get logout => _t('logout');
  String get offlineMode => _t('offlineMode');
  String get noNotes => _t('noNotes');
  String get newNote => _t('newNote');
  String get editNote => _t('editNote');
  String get noteTitle => _t('noteTitle');
  String get noteContent => _t('noteContent');
  String get addImage => _t('addImage');
  String get fromGallery => _t('fromGallery');
  String get fromCamera => _t('fromCamera');
  String get styleNormal => _t('styleNormal');
  String get styleHeading => _t('styleHeading');
  String get styleHighlight => _t('styleHighlight');
  String get sizeLabel => _t('sizeLabel');
  String get sizeSmall => _t('sizeSmall');
  String get sizeMedium => _t('sizeMedium');
  String get sizeFull => _t('sizeFull');
  String get addFile => _t('addFile');
  String get recordAudio => _t('recordAudio');
  String get recording => _t('recording');
  String get audioLabel => _t('audioLabel');
  String get micDenied => _t('micDenied');
  String get fileOpenFail => _t('fileOpenFail');
  String get aiImprove => _t('aiImprove');
  String get aiWorking => _t('aiWorking');
  String get delete => _t('delete');
  String get deleteNoteTitle => _t('deleteNoteTitle');
  String get deleteNoteBody => _t('deleteNoteBody');
  String get cancel => _t('cancel');
  String get save => _t('save');
  String get invalidEmail => _t('invalidEmail');
  String get invalidPhone => _t('invalidPhone');
  String get passwordTooShort => _t('passwordTooShort');
  String get errEmailTaken => _t('errEmailTaken');
  String get errUserNotFound => _t('errUserNotFound');
  String get errWrongPassword => _t('errWrongPassword');
  String get errBiometricNoUser => _t('errBiometricNoUser');
  String get errBiometricFailed => _t('errBiometricFailed');
  String get errNoCreds => _t('errNoCreds');
  String get errWeakPassword => _t('errWeakPassword');
  String get errNetwork => _t('errNetwork');
  String get errTooMany => _t('errTooMany');
  String get errGeneric => _t('errGeneric');
  String get verifyEmailBody => _t('verifyEmailBody');
  String get unlockTitle => _t('unlockTitle');
  String get unlockButton => _t('unlockButton');
  String get forgotPassword => _t('forgotPassword');
  String get resetSent => _t('resetSent');
  String get enterEmailFirst => _t('enterEmailFirst');
  String get settings => _t('settings');
  String get appearance => _t('appearance');
  String get themeLight => _t('themeLight');
  String get themeDark => _t('themeDark');
  String get themeSystem => _t('themeSystem');
  String get language => _t('language');
  String get security => _t('security');
  String get account => _t('account');
  String get biometricLock => _t('biometricLock');
  String get biometricLockDesc => _t('biometricLockDesc');
  String get biometricUnavailable => _t('biometricUnavailable');
  String get searchHint => _t('searchHint');
  String get noSearchResults => _t('noSearchResults');
  String get categoryHint => _t('categoryHint');
  String get notesTab => _t('notesTab');
  String get categoriesTab => _t('categoriesTab');
  String get uncategorized => _t('uncategorized');
  String get noCategories => _t('noCategories');
  String get checklistItem => _t('checklistItem');
  String get moveToTrashTitle => _t('moveToTrashTitle');
  String get moveToTrashBody => _t('moveToTrashBody');
  String get deleteCategoryTitle => _t('deleteCategoryTitle');
  String get deleteCategoryBody => _t('deleteCategoryBody');
  String get deleteCategoryKeepNotes => _t('deleteCategoryKeepNotes');
  String get deleteCategoryWithNotes => _t('deleteCategoryWithNotes');
  String get trash => _t('trash');
  String get trashSubtitle => _t('trashSubtitle');
  String get trashEmpty => _t('trashEmpty');
  String get trashHint => _t('trashHint');
  String get emptyTrash => _t('emptyTrash');
  String get emptyTrashBody => _t('emptyTrashBody');
  String get restore => _t('restore');
  String get deleteForever => _t('deleteForever');
  String get deleteForeverTitle => _t('deleteForeverTitle');
  String get deleteForeverBody => _t('deleteForeverBody');
  String get daysLeftPrefix => _t('daysLeftPrefix');
  String get daysLeftSuffix => _t('daysLeftSuffix');
  String get selectedSuffix => _t('selectedSuffix');
  String get selectAll => _t('selectAll');
  String get deleteSelectedTitle => _t('deleteSelectedTitle');
  String get deleteSelectedBody => _t('deleteSelectedBody');
  String get verifyTitle => _t('verifyTitle');
  String get verifySubtitle => _t('verifySubtitle');
  String get smsTitle => _t('smsTitle');
  String get smsSubtitle => _t('smsSubtitle');
  String get verify => _t('verify');
  String get resendCode => _t('resendCode');
  String get codeResent => _t('codeResent');
  String get demoCodeHint => _t('demoCodeHint');
  String get accountExistsTitle => _t('accountExistsTitle');
  String get accountExistsBody => _t('accountExistsBody');
  String get goToLogin => _t('goToLogin');
  String get errWrongCode => _t('errWrongCode');
  String get errMailFailed => _t('errMailFailed');
  String get errSmsFailed => _t('errSmsFailed');
  String get errSessionExpired => _t('errSessionExpired');
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) =>
      ['tr', 'en'].contains(locale.languageCode);

  @override
  Future<AppLocalizations> load(Locale locale) async =>
      AppLocalizations(locale);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}
