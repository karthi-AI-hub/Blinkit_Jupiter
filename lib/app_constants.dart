
class AppConstants {
  // Route Names
  static const String splashRoute = '/splash';
  static const String onboardingRoute = '/onboarding';
  static const String loginRoute = '/login';
  static const String signupRoute = '/signup';
  static const String otpRoute = '/otp';
  static const String homeRoute = '/home';
  static const String categoryRoute = '/category';
  static const String productRoute = '/product';
  static const String cartRoute = '/cart';
  static const String checkoutRoute = '/checkout';
  static const String orderRoute = '/order';
  static const String profileRoute = '/profile';
  static const String addressRoute = '/address';
  static const String searchRoute = '/search';
  static const String trackingRoute = '/tracking';
  
  // Asset Paths
  static const String logoPath = 'assets/images/logo.png';
  static const String splashLogoPath = 'assets/images/splash_logo.png';
  static const String onboardingPath = 'assets/images/onboarding/';
  static const String categoryIconsPath = 'assets/images/categories/';
  static const String emptyCartPath = 'assets/images/empty_cart.png';
  static const String noInternetPath = 'assets/images/no_internet.png';
  static const String errorPath = 'assets/images/error.png';
  
  // Animation Paths
  static const String loadingAnimationPath = 'assets/animations/loading.json';
  static const String successAnimationPath = 'assets/animations/success.json';
  static const String errorAnimationPath = 'assets/animations/error.json';
  static const String emptyAnimationPath = 'assets/animations/empty.json';
  
  // API Endpoints
  static const String productsEndpoint = '/products';
  static const String categoriesEndpoint = '/categories';
  static const String ordersEndpoint = '/orders';
  static const String usersEndpoint = '/users';
  static const String addressesEndpoint = '/addresses';
  static const String paymentsEndpoint = '/payments';
  static const String analyticsEndpoint = '/analytics';
  
  // Error Messages
  static const String networkError = 'Network connection failed. Please check your internet connection.';
  static const String serverError = 'Server error occurred. Please try again later.';
  static const String authError = 'Authentication failed. Please login again.';
  static const String validationError = 'Please check your input and try again.';
  static const String locationError = 'Unable to get your location. Please enable location services.';
  static const String paymentError = 'Payment failed. Please try again.';
  static const String outOfStockError = 'This item is currently out of stock.';
  static const String deliveryError = 'Delivery not available in your area.';
  
  // Success Messages
  static const String loginSuccess = 'Login successful!';
  static const String signupSuccess = 'Account created successfully!';
  static const String orderSuccess = 'Order placed successfully!';
  static const String paymentSuccess = 'Payment completed successfully!';
  static const String profileUpdateSuccess = 'Profile updated successfully!';
  static const String addressAddedSuccess = 'Address added successfully!';
  
  // Validation Messages
  static const String emailRequired = 'Email is required';
  static const String emailInvalid = 'Please enter a valid email';
  static const String passwordRequired = 'Password is required';
  static const String passwordTooShort = 'Password must be at least 6 characters';
  static const String nameRequired = 'Name is required';
  static const String phoneRequired = 'Phone number is required';
  static const String phoneInvalid = 'Please enter a valid phone number';
  static const String addressRequired = 'Address is required';
  static const String otpRequired = 'OTP is required';
  static const String otpInvalid = 'Please enter a valid OTP';
  
  // Categories
  static const List<String> categories = [
    'Vegetables & Fruits',
    'Dairy & Breakfast',
    'Munchies',
    'Cold Drinks & Juices',
    'Instant & Frozen Food',
    'Tea, Coffee & Health Drink',
    'Bakery & Biscuits',
    'Sweet Tooth',
    'Atta, Rice & Dal',
    'Dry Fruits, Masala & Oil',
    'Sauces & Spreads',
    'Chicken, Meat & Fish',
    'Organic & Healthy Living',
    'Baby Care',
    'Pharma & Wellness',
    'Cleaning Essentials',
    'Home & Office',
    'Personal Care',
    'Pet Care',
  ];
  
  // Payment Methods
  static const List<String> paymentMethods = [
    'Credit/Debit Card',
    'UPI',
    'Net Banking',
    'Wallet',
    'Cash on Delivery',
  ];
  
  // Order Status Colors
  static const Map<String, String> orderStatusColors = {
    'pending': '#FFA500',
    'confirmed': '#4CAF50',
    'preparing': '#2196F3',
    'outForDelivery': '#FF9800',
    'delivered': '#4CAF50',
    'cancelled': '#F44336',
    'refunded': '#9C27B0',
  };
  
  // Delivery Time Slots
  static const List<String> deliveryTimeSlots = [
    '9:00 AM - 11:00 AM',
    '11:00 AM - 1:00 PM',
    '1:00 PM - 3:00 PM',
    '3:00 PM - 5:00 PM',
    '5:00 PM - 7:00 PM',
    '7:00 PM - 9:00 PM',
  ];
  
  // App Store Links
  static const String playStoreUrl = 'https://play.google.com/store/apps/details?id=com.example.blinkit_app';
  static const String appStoreUrl = 'https://apps.apple.com/app/blinkit-clone/id123456789';
  
  // Social Media Links
  static const String facebookUrl = 'https://facebook.com/blinkitclone';
  static const String twitterUrl = 'https://twitter.com/blinkitclone';
  static const String instagramUrl = 'https://instagram.com/blinkitclone';
  
  // Support Links
  static const String supportEmail = 'support@blinkitclone.com';
  static const String supportPhone = '+91-1234567890';
  static const String privacyPolicyUrl = 'https://blinkitclone.com/privacy';
  static const String termsOfServiceUrl = 'https://blinkitclone.com/terms';
  static const String faqUrl = 'https://blinkitclone.com/faq';
}
