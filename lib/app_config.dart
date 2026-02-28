
class AppConfig {
  // App Information
  static const String appName = 'Blinkit Clone';
  static const String appVersion = '1.0.0';
  static const String appDescription = 'Quick commerce app with 10-minute delivery';
  
  // API Configuration
  static const String supabaseUrl = 'YOUR_SUPABASE_URL';
  static const String supabaseAnonKey = 'YOUR_SUPABASE_ANON_KEY';
  static const String camberApiUrl = 'YOUR_CAMBER_API_URL';
  static const String camberApiKey = 'YOUR_CAMBER_API_KEY';
  
  // Payment Configuration
  static const String razorpayKeyId = 'YOUR_RAZORPAY_KEY_ID';
  static const String razorpayKeySecret = 'YOUR_RAZORPAY_KEY_SECRET';
  
  // Google Maps Configuration
  static const String googleMapsApiKey = 'YOUR_GOOGLE_MAPS_API_KEY';
  
  // Firebase Configuration
  static const String firebaseProjectId = 'YOUR_FIREBASE_PROJECT_ID';
  static const String firebaseApiKey = 'YOUR_FIREBASE_API_KEY';
  static const String firebaseAppId = 'YOUR_FIREBASE_APP_ID';
  
  // Business Logic Configuration
  static const double freeDeliveryThreshold = 199.0;
  static const double deliveryFee = 25.0;
  static const double platformFee = 2.0;
  static const int maxDeliveryRadius = 5000; // meters
  static const int baseDeliveryTime = 15; // minutes
  static const int maxCartItems = 50;
  
  // Cache Configuration
  static const int cacheExpiryHours = 24;
  static const int maxCacheSize = 100; // MB
  
  // Feature Flags
  static const bool enableCamberAnalytics = true;
  static const bool enablePushNotifications = true;
  static const bool enableLocationTracking = true;
  static const bool enableOfflineMode = true;
  static const bool enableDarkMode = true;
  
  // Development Configuration
  static const bool isDebugMode = true;
  static const bool enableLogging = true;
  static const bool enableCrashReporting = true;
  
  // UI Configuration
  static const double defaultPadding = 16.0;
  static const double defaultRadius = 12.0;
  static const double defaultElevation = 4.0;
  
  // Animation Configuration
  static const int defaultAnimationDuration = 300; // milliseconds
  static const int splashScreenDuration = 3000; // milliseconds
  
  // Network Configuration
  static const int connectionTimeout = 30; // seconds
  static const int receiveTimeout = 30; // seconds
  static const int maxRetries = 3;
  
  // Storage Configuration
  static const String userBoxName = 'user_box';
  static const String cartBoxName = 'cart_box';
  static const String productBoxName = 'product_box';
  static const String orderBoxName = 'order_box';
  static const String settingsBoxName = 'settings_box';
}
