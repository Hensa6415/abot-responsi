import 'package:flutter/foundation.dart';

class AppConfig {
  AppConfig._();

  static const String apiKey = 'qna-st407';

  static String apiUrl(TargetPlatform platform) {
    if (kIsWeb) {
      return 'http://127.0.0.1:3000/index.php';
    }

    switch (platform) {
      case TargetPlatform.android:
        return 'http://10.0.2.2:3000/index.php';
      case TargetPlatform.iOS:
        return 'http://127.0.0.1:3000/index.php';
      default:
        return 'http://127.0.0.1:3000/index.php';
    }
  }
}
