import 'dart:io';

class AdHelper {
  static String get interstitialId {
    // Provided interstitial unit ID
    const String provided = 'ca-app-pub-6080142828978604/1909904114';
    // Use same id for both platforms if not platform-specific provided
    return provided;
  }

  // Optional: if the other ID is intended for something else later
  static String get otherProvidedUnit => 'ca-app-pub-6080142828978604/6926943999';
}


