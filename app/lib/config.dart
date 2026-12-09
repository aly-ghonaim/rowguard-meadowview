import 'dart:convert';

// Supabase settings, read at build time from app/.env (gitignored):
//   flutter run --dart-define-from-file=.env
// Only the anon (public) key belongs here: it obeys Row-Level Security.
// The Supabase dashboard now calls it the "publishable" key; either works.
const supabaseUrl = String.fromEnvironment('SUPABASE_URL');
const supabaseAnonKey = String.fromEnvironment('SUPABASE_ANON_KEY');

/// True if [key] is a Supabase SECRET key (new `sb_secret_` format, or an
/// old JWT whose role is `service_role`). The app refuses to start with one,
/// because that key bypasses every security rule in the database.
bool looksLikeSecretKey(String key) {
  if (key.startsWith('sb_secret_')) return true;
  final parts = key.split('.');
  if (parts.length != 3) return false;
  try {
    final payload = utf8.decode(
      base64Url.decode(base64Url.normalize(parts[1])),
    );
    return (jsonDecode(payload) as Map<String, dynamic>)['role'] ==
        'service_role';
  } on FormatException {
    return false;
  }
}
