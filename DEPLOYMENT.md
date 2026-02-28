
# Deployment Guide

## Production Deployment Checklist

### Pre-Deployment
- [ ] All tests passing
- [ ] Code review completed
- [ ] Environment variables configured
- [ ] Database migrations applied
- [ ] API keys secured
- [ ] Performance testing completed

### Flutter App Deployment

#### Android Deployment

##### 1. Prepare Release Build
```bash
# Clean project
flutter clean
flutter pub get

# Build release APK
flutter build apk --release --split-per-abi

# Build App Bundle (recommended for Play Store)
flutter build appbundle --release
```

##### 2. Google Play Store
1. Create Google Play Console account
2. Create new application
3. Upload App Bundle
4. Configure store listing
5. Set up pricing and distribution
6. Submit for review

#### iOS Deployment

##### 1. Prepare Release Build
```bash
# Build for iOS
flutter build ios --release
```

##### 2. App Store Connect
1. Open project in Xcode
2. Archive the application
3. Upload to App Store Connect
4. Configure app metadata
5. Submit for review

### Backend Deployment (Supabase)

#### Production Database
1. Upgrade to production plan
2. Configure custom domain
3. Set up database backups
4. Configure monitoring
5. Set up alerts

#### Security Configuration
```sql
-- Revoke public access where needed
REVOKE ALL ON SCHEMA public FROM PUBLIC;

-- Configure RLS policies
ALTER TABLE products ENABLE ROW LEVEL SECURITY;
ALTER TABLE orders ENABLE ROW LEVEL SECURITY;

-- Set up audit logging
CREATE TABLE audit_log (
  id SERIAL PRIMARY KEY,
  table_name TEXT,
  operation TEXT,
  old_data JSONB,
  new_data JSONB,
  user_id UUID,
  timestamp TIMESTAMP DEFAULT NOW()
);
```

### Camber Analytics Deployment

#### 1. Production Environment Setup
```bash
# Create production environment
camber env create production

# Deploy analytics scripts
camber deploy --env production camber_analytics/
```

#### 2. Job Scheduling
```python
# Schedule recurring analytics jobs
camber schedule create   --name "daily_demand_forecast"   --script "demand_forecasting.py"   --schedule "0 2 * * *"   --env production
```

#### 3. Monitoring Setup
```bash
# Set up monitoring
camber monitor create   --name "analytics_health"   --script "health_check.py"   --interval "5m"
```

### Environment Configuration

#### Production Environment Variables
```bash
# Supabase
SUPABASE_URL=https://your-project.supabase.co
SUPABASE_ANON_KEY=your-anon-key
SUPABASE_SERVICE_KEY=your-service-key

# Camber
CAMBER_API_URL=https://api.cambercloud.com
CAMBER_API_KEY=your-api-key

# External APIs
GOOGLE_MAPS_API_KEY=your-maps-key
RAZORPAY_KEY_ID=your-razorpay-key
RAZORPAY_KEY_SECRET=your-razorpay-secret

# Firebase
FIREBASE_PROJECT_ID=your-project-id
FIREBASE_API_KEY=your-api-key
```

### Monitoring and Analytics

#### Application Monitoring
```dart
// Crashlytics integration
import 'package:firebase_crashlytics/firebase_crashlytics.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Set up Crashlytics
  FlutterError.onError = FirebaseCrashlytics.instance.recordFlutterError;
  
  runApp(MyApp());
}
```

#### Performance Monitoring
```dart
// Performance monitoring
import 'package:firebase_performance/firebase_performance.dart';

class ApiService {
  static Future<void> trackApiCall(String endpoint) async {
    final trace = FirebasePerformance.instance.newTrace('api_call_$endpoint');
    await trace.start();
    
    try {
      // API call
      await makeApiCall(endpoint);
    } finally {
      await trace.stop();
    }
  }
}
```

### Security Hardening

#### API Security
```dart
// API key obfuscation
class SecureConfig {
  static String get apiKey {
    // Use flutter_dotenv or secure storage
    return dotenv.env['API_KEY'] ?? '';
  }
}
```

#### Network Security
```dart
// Certificate pinning
import 'package:dio_certificate_pinning/dio_certificate_pinning.dart';

final dio = Dio();
dio.interceptors.add(
  CertificatePinningInterceptor(
    allowedSHAFingerprints: ['YOUR_SHA_FINGERPRINT'],
  ),
);
```

### Backup and Recovery

#### Database Backup
```sql
-- Automated backups in Supabase
-- Configure in Supabase dashboard:
-- 1. Go to Settings > Database
-- 2. Enable automated backups
-- 3. Set retention period
-- 4. Configure backup schedule
```

#### Data Recovery Plan
1. Regular database backups
2. Code repository backups
3. Configuration backups
4. Disaster recovery procedures

### Performance Optimization

#### App Performance
```dart
// Image optimization
CachedNetworkImage(
  imageUrl: imageUrl,
  placeholder: (context, url) => CircularProgressIndicator(),
  errorWidget: (context, url, error) => Icon(Icons.error),
  memCacheWidth: 300,
  memCacheHeight: 300,
);

// List optimization
ListView.builder(
  itemCount: items.length,
  itemBuilder: (context, index) {
    return ListTile(
      title: Text(items[index].name),
    );
  },
);
```

#### Database Performance
```sql
-- Add indexes for better performance
CREATE INDEX idx_products_category ON products(category_id);
CREATE INDEX idx_orders_user ON orders(user_id);
CREATE INDEX idx_orders_date ON orders(order_date);

-- Optimize queries
EXPLAIN ANALYZE SELECT * FROM products WHERE category_id = 'uuid';
```

### Scaling Considerations

#### Horizontal Scaling
- Use Supabase's built-in scaling
- Implement caching strategies
- Optimize database queries
- Use CDN for static assets

#### Load Testing
```bash
# Use tools like Artillery or k6
artillery quick --count 100 --num 10 https://your-api.com/endpoint
```

### Maintenance

#### Regular Tasks
- [ ] Monitor application performance
- [ ] Review error logs
- [ ] Update dependencies
- [ ] Security patches
- [ ] Database maintenance
- [ ] Backup verification

#### Update Process
1. Test updates in staging
2. Schedule maintenance window
3. Deploy updates
4. Verify functionality
5. Monitor for issues

### Rollback Plan

#### Quick Rollback
```bash
# Flutter app rollback
# Use Play Console or App Store Connect to rollback

# Database rollback
# Restore from backup if needed
```

#### Emergency Procedures
1. Identify issue severity
2. Implement immediate fix or rollback
3. Communicate with users
4. Post-incident analysis

## Support and Maintenance

### Monitoring Dashboards
- Application performance metrics
- Error tracking and alerts
- User analytics
- Business metrics

### Support Channels
- In-app support chat
- Email support
- Knowledge base
- Community forums

### Documentation Updates
- Keep deployment docs current
- Update API documentation
- Maintain troubleshooting guides
- Version release notes
