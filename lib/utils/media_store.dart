import 'package:path_provider/path_provider.dart';

/// Görsel/dosya/ses yollarını yönetir.

class MediaStore {
  static String _docsPath = '';

  // Uygulama açılırken bir kez çağrılır (main içinde)
  static Future<void> init() async {
    final dir = await getApplicationDocumentsDirectory();
    _docsPath = dir.path;
  }

  // Bir yoldan yalnızca dosya adını alır
  static String basename(String path) {
    if (path.isEmpty) return path;
    return path.split('/').last;
  }

  // Kayıtlı değeri o anki belgeler klasöründeki geçerli mutlak yola çevirir
  static String resolve(String stored) {
    if (stored.isEmpty) return stored;
    final name = basename(stored);
    if (_docsPath.isEmpty) return stored;
    return '$_docsPath/$name';
  }
}
