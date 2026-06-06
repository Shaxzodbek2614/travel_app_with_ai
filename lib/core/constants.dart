class AppConstants {
  static const String supabaseUrl = String.fromEnvironment(
    'SUPABASE_URL',
    defaultValue: 'https://gnidjebebzodprekkzlf.supabase.co',
  );

  static const String supabaseAnonKey = String.fromEnvironment(
    'SUPABASE_ANON_KEY',
    defaultValue: 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImduaWRqZWJlYnpvZHByZWtremxmIiwicm9sZSI6ImFub24iLCJpYXQiOjE3ODA2NjE5NDIsImV4cCI6MjA5NjIzNzk0Mn0.guf4w9RsL9Ssjh_aUxLN698Zrs7IAu-1PuDBgymdKMI',
  );

  static const String googleWebClientId = String.fromEnvironment(
    'GOOGLE_WEB_CLIENT_ID',
    defaultValue: 'your-google-web-client-id.apps.googleusercontent.com',
  );
}
