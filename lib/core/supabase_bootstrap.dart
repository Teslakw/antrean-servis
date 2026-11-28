import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Bootstrap Supabase.
///
/// Nilai dibaca dari `--dart-define` atau
/// `--dart-define-from-file=config/supabase.json`.
/// Kalau kosong, aplikasi tetap memakai data lokal.
class SupabaseBootstrap {
  const SupabaseBootstrap._();

  static const String url = String.fromEnvironment('SUPABASE_URL');
  static const String publishableKey =
      String.fromEnvironment('SUPABASE_PUBLISHABLE_KEY');
  static const String anonKey = String.fromEnvironment('SUPABASE_ANON_KEY');

  static String get clientKey =>
      publishableKey.isNotEmpty ? publishableKey : anonKey;

  static bool get isConfigured => url.isNotEmpty && clientKey.isNotEmpty;

  static Future<void> initialize() async {
    if (!isConfigured) return;
    try {
      await Supabase.initialize(url: url, publishableKey: clientKey);
    } catch (error) {
      if (kDebugMode) {
        debugPrint('Supabase gagal diinisialisasi: $error');
      }
    }
  }
}
