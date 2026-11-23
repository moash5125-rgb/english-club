import 'package:supabase_flutter/supabase_flutter.dart';

/// Configuration for Supabase backend.
/// Default values are empty strings to ensure the app works 100% offline out-of-the-box.
class SupabaseConfig {
  static const String supabaseUrl = String.fromEnvironment(
    'SUPABASE_URL',
    defaultValue: '',
  );

  static const String supabaseAnonKey = String.fromEnvironment(
    'SUPABASE_ANON_KEY',
    defaultValue: '',
  );

  static bool get isConfigured =>
      supabaseUrl.trim().isNotEmpty && supabaseAnonKey.trim().isNotEmpty;

  /// Attempts to initialize Supabase if valid credentials are provided.
  /// If unconfigured or offline, gracefully catches errors and leaves sync engine offline.
  static Future<bool> initializeIfConfigured() async {
    if (!isConfigured) {
      return false;
    }
    try {
      await Supabase.initialize(
        url: supabaseUrl,
        publishableKey: supabaseAnonKey,
      );
      return true;
    } catch (_) {
      return false;
    }
  }

  static SupabaseClient? get client {
    if (!isConfigured) return null;
    try {
      return Supabase.instance.client;
    } catch (_) {
      return null;
    }
  }
}
