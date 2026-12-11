/// Configuración que llega en la compilación con
/// `--dart-define-from-file=config/dev.json`. Nada de esto es secreto: la
/// publishable key de Supabase es pública y la protege el RLS. La secret key
/// nunca va en la app.
class Config {
  const Config({
    required this.supabaseUrl,
    required this.supabasePublishableKey,
    required this.apiUrl,
  });

  factory Config.desdeEntorno() {
    const supabaseUrl = String.fromEnvironment('SUPABASE_URL');
    const llave = String.fromEnvironment('SUPABASE_PUBLISHABLE_KEY');
    const apiUrl = String.fromEnvironment(
      'API_URL',
      defaultValue: 'http://localhost:3000/api',
    );
    final faltan = [
      if (supabaseUrl.isEmpty) 'SUPABASE_URL',
      if (llave.isEmpty) 'SUPABASE_PUBLISHABLE_KEY',
    ];
    if (faltan.isNotEmpty) {
      throw StateError(
        'Falta ${faltan.join(' y ')}. Copia config/ejemplo.json como '
        'config/dev.json y ejecuta con --dart-define-from-file=config/dev.json',
      );
    }
    if (llave.startsWith('sb_secret_')) {
      throw StateError(
        'Esa es la secret key: nunca va en la app. Usa la publishable key.',
      );
    }
    return const Config(
      supabaseUrl: supabaseUrl,
      supabasePublishableKey: llave,
      apiUrl: apiUrl,
    );
  }

  final String supabaseUrl;
  final String supabasePublishableKey;
  final String apiUrl;
}
