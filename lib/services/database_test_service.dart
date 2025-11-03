import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:logger/logger.dart';

class DatabaseTestService {
  final logger = Logger();

  Future<void> testDatabaseConnection() async {
    try {
      logger.d('Testing database connection...');

      // Test basic connection
      final response = await Supabase.instance.client
          .from('profiles')
          .select('count')
          .limit(1);
      logger.d('Database connection successful');

      // Test table structure
      await _testTableStructure();
    } catch (e) {
      logger.e('Database connection test failed: $e');
      rethrow;
    }
  }

  Future<void> _testTableStructure() async {
    try {
      // Test profiles table
      final profilesResponse = await Supabase.instance.client
          .from('profiles')
          .select('id, email, full_name, avatar_url, updated_at')
          .limit(1);
      logger.d('Profiles table structure test passed');

      // Test users table
      final usersResponse = await Supabase.instance.client
          .from('users')
          .select('id, user_name, email, phone_number, created_at, updated_at')
          .limit(1);
      logger.d('Users table structure test passed');
    } catch (e) {
      logger.e('Table structure test failed: $e');
      rethrow;
    }
  }

  Future<void> testUserInsertion(
    String testUserId,
    String testEmail,
    String testName,
  ) async {
    try {
      logger.d('Testing user data insertion...');

      final now = DateTime.now().toIso8601String();

      // Test profiles table insertion
      await Supabase.instance.client.from('profiles').upsert({
        'id': testUserId,
        'email': testEmail,
        'full_name': testName,
        'avatar_url': null,
        'updated_at': now,
      });
      logger.d('Profiles table insertion test passed');

      // Test users table insertion
      await Supabase.instance.client.from('users').upsert({
        'id': testUserId,
        'user_name': testName,
        'email': testEmail,
        'phone_number': '',
        'created_at': now,
        'updated_at': now,
      });
      logger.d('Users table insertion test passed');

      // Clean up test data
      await Supabase.instance.client
          .from('profiles')
          .delete()
          .eq('id', testUserId);
      await Supabase.instance.client
          .from('users')
          .delete()
          .eq('id', testUserId);
      logger.d('Test data cleaned up');
    } catch (e) {
      logger.e('User insertion test failed: $e');
      rethrow;
    }
  }
}
