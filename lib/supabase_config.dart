import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseConfig {
  static const String supabaseUrl =
      'https://hccikyqovloyewtqjtaf.supabase.co'; // https://xxxxx.supabase.co
  static const String supabaseAnonKey =
      'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImhjY2lreXFvdmxveWV3dHFqdGFmIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NjM5ODY0NjcsImV4cCI6MjA3OTU2MjQ2N30.i2TIWlxQzYS5sP_Is_UHj2FcFRO1eZH5V_aGlJ9B8tU';

  static Future<void> initialize() async {
    await Supabase.initialize(
      url: supabaseUrl,
      anonKey: supabaseAnonKey,
    );
  }

  static SupabaseClient get client => Supabase.instance.client;
  static SupabaseStorageClient get storage => client.storage;
}
