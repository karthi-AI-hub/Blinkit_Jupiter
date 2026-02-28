
# Complete Setup Guide

## Step-by-Step Setup Instructions

### 1. Environment Setup

#### Install Flutter
```bash
# Download Flutter SDK
git clone https://github.com/flutter/flutter.git -b stable
export PATH="$PATH:`pwd`/flutter/bin"

# Verify installation
flutter doctor
```

#### Install Dependencies
```bash
# Android Studio (for Android development)
# Xcode (for iOS development - macOS only)
# VS Code with Flutter extension
```

### 2. Project Setup

#### Clone and Initialize
```bash
git clone <repository-url>
cd blinkit_app
flutter pub get
```

#### Generate Code
```bash
# Generate Hive type adapters
flutter packages pub run build_runner build

# Clean and rebuild if needed
flutter packages pub run build_runner build --delete-conflicting-outputs
```

### 3. Supabase Configuration

#### Create Supabase Project
1. Go to [supabase.com](https://supabase.com)
2. Create new project
3. Note down Project URL and Anon Key

#### Database Setup
```sql
-- Run this SQL in Supabase SQL Editor

-- Enable UUID extension
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- Users table (extends Supabase auth.users)
CREATE TABLE public.users (
  id UUID REFERENCES auth.users(id) PRIMARY KEY,
  email TEXT NOT NULL,
  name TEXT,
  phone TEXT,
  profile_image TEXT,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Categories table
CREATE TABLE public.categories (
  id UUID DEFAULT uuid_generate_v4() PRIMARY KEY,
  name TEXT NOT NULL,
  image_url TEXT NOT NULL,
  description TEXT,
  is_active BOOLEAN DEFAULT true,
  sort_order INTEGER DEFAULT 0,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Products table
CREATE TABLE public.products (
  id UUID DEFAULT uuid_generate_v4() PRIMARY KEY,
  name TEXT NOT NULL,
  description TEXT,
  price DECIMAL(10,2) NOT NULL,
  discount_price DECIMAL(10,2),
  image_url TEXT NOT NULL,
  images TEXT[] DEFAULT '{}',
  category_id UUID REFERENCES categories(id),
  category_name TEXT NOT NULL,
  stock INTEGER DEFAULT 0,
  unit TEXT NOT NULL,
  rating DECIMAL(3,2) DEFAULT 0,
  review_count INTEGER DEFAULT 0,
  is_available BOOLEAN DEFAULT true,
  nutrition_info JSONB DEFAULT '{}',
  tags TEXT[] DEFAULT '{}',
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Addresses table
CREATE TABLE public.addresses (
  id UUID DEFAULT uuid_generate_v4() PRIMARY KEY,
  user_id UUID REFERENCES users(id) ON DELETE CASCADE,
  title TEXT NOT NULL,
  full_address TEXT NOT NULL,
  latitude DECIMAL(10,8) NOT NULL,
  longitude DECIMAL(11,8) NOT NULL,
  landmark TEXT,
  is_default BOOLEAN DEFAULT false,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Orders table
CREATE TABLE public.orders (
  id UUID DEFAULT uuid_generate_v4() PRIMARY KEY,
  user_id UUID REFERENCES users(id),
  items JSONB NOT NULL,
  subtotal DECIMAL(10,2) NOT NULL,
  delivery_fee DECIMAL(10,2) NOT NULL,
  platform_fee DECIMAL(10,2) NOT NULL,
  total DECIMAL(10,2) NOT NULL,
  status INTEGER DEFAULT 0,
  payment_status INTEGER DEFAULT 0,
  payment_method TEXT NOT NULL,
  delivery_address JSONB NOT NULL,
  order_date TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  delivery_date TIMESTAMP WITH TIME ZONE,
  delivery_instructions TEXT,
  tracking_id TEXT,
  status_updates JSONB DEFAULT '[]'
);

-- Enable Row Level Security
ALTER TABLE users ENABLE ROW LEVEL SECURITY;
ALTER TABLE addresses ENABLE ROW LEVEL SECURITY;
ALTER TABLE orders ENABLE ROW LEVEL SECURITY;

-- RLS Policies
CREATE POLICY "Users can view own profile" ON users
  FOR SELECT USING (auth.uid() = id);

CREATE POLICY "Users can update own profile" ON users
  FOR UPDATE USING (auth.uid() = id);

CREATE POLICY "Users can view own addresses" ON addresses
  FOR ALL USING (auth.uid() = user_id);

CREATE POLICY "Users can view own orders" ON orders
  FOR SELECT USING (auth.uid() = user_id);

-- Public read access for categories and products
CREATE POLICY "Anyone can view categories" ON categories
  FOR SELECT USING (is_active = true);

CREATE POLICY "Anyone can view products" ON products
  FOR SELECT USING (is_available = true);
```

#### Authentication Setup
1. Go to Authentication > Settings
2. Enable Email and Phone providers
3. Configure email templates
4. Set up phone authentication (optional)

### 4. Camber Integration

#### Create Camber Account
1. Sign up at [cambercloud.com](https://cambercloud.com)
2. Create new project
3. Get API credentials

#### Upload Analytics Scripts
```bash
# Upload Python scripts to Camber
camber upload camber_analytics/demand_forecasting.py
camber upload camber_analytics/route_optimization.py
camber upload camber_analytics/customer_behavior_analysis.py
```

### 5. API Keys Configuration

Create `lib/config/secrets.dart`:
```dart
class Secrets {
  static const String supabaseUrl = 'YOUR_SUPABASE_URL';
  static const String supabaseAnonKey = 'YOUR_SUPABASE_ANON_KEY';
  static const String camberApiUrl = 'YOUR_CAMBER_API_URL';
  static const String camberApiKey = 'YOUR_CAMBER_API_KEY';
  static const String googleMapsApiKey = 'YOUR_GOOGLE_MAPS_API_KEY';
  static const String razorpayKeyId = 'YOUR_RAZORPAY_KEY_ID';
}
```

### 6. Google Maps Setup

#### Android Configuration
Add to `android/app/src/main/AndroidManifest.xml`:
```xml
<meta-data
    android:name="com.google.android.geo.API_KEY"
    android:value="YOUR_GOOGLE_MAPS_API_KEY" />
```

#### iOS Configuration
Add to `ios/Runner/AppDelegate.swift`:
```swift
import GoogleMaps

@UIApplicationMain
@objc class AppDelegate: FlutterAppDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    GMSServices.provideAPIKey("YOUR_GOOGLE_MAPS_API_KEY")
    GeneratedPluginRegistrant.register(with: self)
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }
}
```

### 7. Firebase Setup (for Push Notifications)

#### Create Firebase Project
1. Go to [Firebase Console](https://console.firebase.google.com)
2. Create new project
3. Add Android/iOS apps
4. Download configuration files

#### Android Setup
1. Download `google-services.json`
2. Place in `android/app/`
3. Update `android/build.gradle` and `android/app/build.gradle`

#### iOS Setup
1. Download `GoogleService-Info.plist`
2. Add to `ios/Runner/`
3. Update `ios/Runner/Info.plist`

### 8. Payment Gateway Setup

#### Razorpay Configuration
1. Create Razorpay account
2. Get API keys from dashboard
3. Configure webhook URLs
4. Test payment flow

### 9. Testing Setup

#### Unit Tests
```bash
flutter test
```

#### Integration Tests
```bash
flutter test integration_test/
```

#### Device Testing
```bash
# Run on connected device
flutter run

# Run on specific device
flutter run -d <device-id>
```

### 10. Production Deployment

#### Android Release
```bash
# Generate keystore
keytool -genkey -v -keystore ~/upload-keystore.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload

# Build release APK
flutter build apk --release

# Build App Bundle
flutter build appbundle --release
```

#### iOS Release
```bash
# Build for iOS
flutter build ios --release

# Archive in Xcode
# Upload to App Store Connect
```

## Troubleshooting

### Common Issues

#### Flutter Doctor Issues
```bash
flutter doctor --android-licenses
flutter clean
flutter pub get
```

#### Build Errors
```bash
cd android && ./gradlew clean
cd .. && flutter clean
flutter pub get
flutter build apk
```

#### Supabase Connection Issues
- Check URL and API key
- Verify network connectivity
- Check RLS policies

#### Camber Integration Issues
- Verify API credentials
- Check Python script syntax
- Monitor job execution logs

### Performance Optimization

#### App Size Reduction
```bash
flutter build apk --split-per-abi
flutter build appbundle
```

#### Memory Optimization
- Use cached network images
- Implement lazy loading
- Dispose controllers properly

#### Network Optimization
- Implement request caching
- Use connection pooling
- Optimize image sizes

## Support

For technical support:
- Check documentation
- Review error logs
- Contact support team
- Join community forums
