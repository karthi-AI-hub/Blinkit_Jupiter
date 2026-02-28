
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/user_model.dart';
import 'supabase_service.dart';

class AuthService {
  static final SupabaseClient _client = SupabaseService.client;
  
  // Sign up with email and password
  static Future<AuthResponse> signUp({
    required String email,
    required String password,
    String? name,
    String? phone,
  }) async {
    final response = await _client.auth.signUp(
      email: email,
      password: password,
      data: {
        'name': name,
        'phone': phone,
      },
    );
    
    if (response.user != null) {
      await _createUserProfile(response.user!, name, phone);
    }
    
    return response;
  }
  
  // Sign in with email and password
  static Future<AuthResponse> signIn({
    required String email,
    required String password,
  }) async {
    return await _client.auth.signInWithPassword(
      email: email,
      password: password,
    );
  }
  
  // Sign in with phone OTP
  static Future<void> signInWithPhone(String phone) async {
    await _client.auth.signInWithOtp(phone: phone);
  }
  
  // Verify OTP
  static Future<AuthResponse> verifyOTP({
    required String phone,
    required String token,
  }) async {
    return await _client.auth.verifyOTP(
      type: OtpType.sms,
      phone: phone,
      token: token,
    );
  }
  
  // Sign out
  static Future<void> signOut() async {
    await _client.auth.signOut();
  }
  
  // Get current user profile
  static Future<UserModel?> getCurrentUserProfile() async {
    final user = _client.auth.currentUser;
    if (user == null) return null;
    
    final response = await _client
        .from('users')
        .select('*, addresses(*)')
        .eq('id', user.id)
        .single();
    
    return UserModel.fromJson(response);
  }
  
  // Update user profile
  static Future<UserModel> updateUserProfile({
    String? name,
    String? phone,
    String? profileImage,
  }) async {
    final user = _client.auth.currentUser;
    if (user == null) throw Exception('User not authenticated');
    
    final updates = <String, dynamic>{
      'updated_at': DateTime.now().toIso8601String(),
    };
    
    if (name != null) updates['name'] = name;
    if (phone != null) updates['phone'] = phone;
    if (profileImage != null) updates['profile_image'] = profileImage;
    
    final response = await _client
        .from('users')
        .update(updates)
        .eq('id', user.id)
        .select('*, addresses(*)')
        .single();
    
    return UserModel.fromJson(response);
  }
  
  // Reset password
  static Future<void> resetPassword(String email) async {
    await _client.auth.resetPasswordForEmail(email);
  }
  
  // Create user profile in database
  static Future<void> _createUserProfile(
    User user,
    String? name,
    String? phone,
  ) async {
    await _client.from('users').insert({
      'id': user.id,
      'email': user.email,
      'name': name,
      'phone': phone,
      'created_at': DateTime.now().toIso8601String(),
      'updated_at': DateTime.now().toIso8601String(),
    });
  }
  
  // Listen to auth state changes
  static Stream<AuthState> get authStateChanges => _client.auth.onAuthStateChange;
}
