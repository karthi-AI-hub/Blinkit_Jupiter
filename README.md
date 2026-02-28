
# Blinkit-Style Quick Commerce App

A complete Flutter mobile application with Supabase backend and Camber analytics integration, designed for 10-minute grocery delivery service.

## 🚀 Features

### Core Features
- **User Authentication**: Email/Phone OTP login with Supabase
- **Product Catalog**: Browse categories, search products, view details
- **Shopping Cart**: Add/remove items, quantity management
- **Order Management**: Place orders, track delivery, order history
- **Location Services**: GPS location, address management
- **Payment Integration**: Razorpay payment gateway
- **Real-time Updates**: Order status updates via Supabase realtime

### Advanced Analytics (Camber Integration)
- **Demand Forecasting**: ML-based product demand prediction
- **Route Optimization**: Delivery route optimization using TSP algorithms
- **Customer Behavior Analysis**: RFM analysis and customer segmentation
- **Real-time Analytics**: Business intelligence and insights

## 🏗️ Architecture

```
┌─────────────────┐    ┌─────────────────┐    ┌─────────────────┐
│   Flutter App   │    │   Supabase      │    │   Camber Cloud  │
│                 │    │                 │    │                 │
│ • UI/UX         │◄──►│ • Database      │    │ • Analytics     │
│ • State Mgmt    │    │ • Auth          │    │ • ML Models     │
│ • Local Storage │    │ • Real-time     │    │ • Optimization  │
│ • API Calls     │    │ • Storage       │    │ • Forecasting   │
└─────────────────┘    └─────────────────┘    └─────────────────┘
```

## 📱 Tech Stack

### Frontend (Flutter)
- **Framework**: Flutter 3.10+
- **State Management**: Riverpod + Provider
- **Local Storage**: Hive
- **HTTP Client**: Dio
- **UI Components**: Material Design 3
- **Maps**: Google Maps
- **Payments**: Razorpay

### Backend (Supabase)
- **Database**: PostgreSQL
- **Authentication**: Supabase Auth
- **Real-time**: Supabase Realtime
- **Storage**: Supabase Storage
- **API**: Auto-generated REST API

### Analytics (Camber)
- **ML Framework**: scikit-learn
- **Data Processing**: pandas, numpy
- **Optimization**: scipy
- **Deployment**: Camber Cloud

## 🛠️ Setup Instructions

### Prerequisites
- Flutter SDK 3.10+
- Dart SDK 3.0+
- Android Studio / VS Code
- Supabase Account
- Camber Account
- Google Maps API Key
- Razorpay Account

### 1. Clone and Setup Flutter Project

```bash
# Clone the project
git clone <your-repo-url>
cd blinkit_app

# Install dependencies
flutter pub get

# Generate Hive adapters
flutter packages pub run build_runner build
```

### 2. Supabase Setup

1. Create a new Supabase project
2. Run the database schema (see `database/schema.sql`)
3. Enable Authentication providers
4. Configure Row Level Security (RLS)
5. Update `lib/utils/app_config.dart` with your Supabase credentials

### 3. Camber Setup

1. Create a Camber account
2. Upload analytics scripts from `camber_analytics/` folder
3. Install Python dependencies:
   ```bash
   pip install -r camber_analytics/requirements.txt
   ```
4. Update `lib/utils/app_config.dart` with Camber API credentials

### 4. Configure API Keys

Update `lib/utils/app_config.dart`:

```dart
class AppConfig {
  // Supabase
  static const String supabaseUrl = 'YOUR_SUPABASE_URL';
  static const String supabaseAnonKey = 'YOUR_SUPABASE_ANON_KEY';
  
  // Camber
  static const String camberApiUrl = 'YOUR_CAMBER_API_URL';
  static const String camberApiKey = 'YOUR_CAMBER_API_KEY';
  
  // Google Maps
  static const String googleMapsApiKey = 'YOUR_GOOGLE_MAPS_API_KEY';
  
  // Razorpay
  static const String razorpayKeyId = 'YOUR_RAZORPAY_KEY_ID';
}
```

### 5. Run the Application

```bash
# Run on Android
flutter run

# Run on iOS
flutter run -d ios

# Build for production
flutter build apk --release
flutter build ios --release
```

## 📊 Database Schema

### Core Tables
- `users` - User profiles and authentication
- `categories` - Product categories
- `products` - Product catalog
- `orders` - Order management
- `order_items` - Order line items
- `addresses` - User delivery addresses
- `cart_items` - Shopping cart (optional, can use local storage)

### Analytics Tables
- `order_analytics` - Aggregated order data
- `product_analytics` - Product performance metrics
- `user_behavior` - User interaction tracking

## 🔧 Key Components

### Models
- `UserModel` - User data and addresses
- `Product` - Product information
- `CartItem` - Shopping cart items
- `Order` - Order and delivery tracking

### Services
- `AuthService` - Authentication management
- `ProductService` - Product catalog operations
- `OrderService` - Order processing
- `CamberService` - Analytics integration
- `LocationService` - GPS and address services

### Screens
- `SplashScreen` - App initialization
- `LoginScreen` - User authentication
- `HomeScreen` - Main dashboard
- `ProductScreen` - Product details
- `CartScreen` - Shopping cart
- `CheckoutScreen` - Order placement
- `OrderTrackingScreen` - Delivery tracking

## 🚀 Camber Analytics Integration

### 1. Demand Forecasting
```dart
// Trigger demand forecasting
final jobId = await CamberService.submitAnalyticsJob(
  jobType: 'demand_forecasting',
  parameters: {
    'product_id': productId,
    'historical_data': orderHistory,
    'forecast_days': 7,
  },
);
```

### 2. Route Optimization
```dart
// Optimize delivery routes
final results = await CamberService.optimizeDeliveryRoute(
  deliveryPoints: deliveryAddresses,
  warehouseLocation: warehouseCoords,
);
```

### 3. Customer Analysis
```dart
// Analyze customer behavior
final analysis = await CamberService.analyzeCustomerBehavior(
  userId: currentUserId,
  purchaseHistory: userOrders,
);
```

## 📈 Business Logic

### Pricing
- Free delivery on orders above ₹199
- Delivery fee: ₹25 for orders below ₹199
- Platform fee: ₹2 per order

### Delivery
- Maximum delivery radius: 5km
- Base delivery time: 15 minutes
- Additional time: 2 minutes per km

### Inventory
- Real-time stock tracking
- Low stock alerts (threshold: 10 items)
- Automatic stock updates on orders

## 🔒 Security Features

- Row Level Security (RLS) in Supabase
- JWT token authentication
- API rate limiting
- Input validation and sanitization
- Secure payment processing

## 🧪 Testing

```bash
# Run unit tests
flutter test

# Run integration tests
flutter test integration_test/

# Run widget tests
flutter test test/widget_test.dart
```

## 📦 Deployment

### Android
```bash
flutter build apk --release
# Upload to Google Play Store
```

### iOS
```bash
flutter build ios --release
# Upload to App Store Connect
```

### Camber Analytics
```bash
# Deploy analytics scripts to Camber
camber deploy camber_analytics/
```

## 🤝 Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Add tests
5. Submit a pull request

## 📄 License

This project is licensed under the MIT License - see the LICENSE file for details.

## 🆘 Support

For support and questions:
- Email: support@blinkitclone.com
- Documentation: [Project Wiki]
- Issues: [GitHub Issues]

## 🔄 Roadmap

- [ ] Voice search integration
- [ ] AR product visualization
- [ ] Subscription-based ordering
- [ ] Multi-language support
- [ ] Dark mode theme
- [ ] Offline mode capabilities
- [ ] Push notification campaigns
- [ ] Loyalty program integration
