// Configuración de la aplicación
// Actualiza estos valores según tu entorno

class AppConfig {
  // Base URL del API Backend
  // Opciones:
  // - Desarrollo local (máquina): 'http://localhost:8001'
  // - Emulador Android: 'http://10.0.2.2:8001' (dirección especial para acceder al host)
  // - Dispositivo físico: 'http://192.168.X.X:8001' (reemplaza con tu IP local)
  // - Docker: 'http://10.0.2.2:8001' (si corres en emulador)
  static const String apiBaseUrl = 'http://10.0.2.2:8001';

  // Timeout para peticiones HTTP (en segundos)
  static const int httpTimeoutSeconds = 15;

  // Nombre de la base de datos SQLite local
  static const String databaseName = 'weather_app.db';

  // Versión de la base de datos
  static const int databaseVersion = 1;

  // Configuración de logging
  static const bool enableDebugLogs = true;

  // Configuración de cache
  static const Duration cacheExpiration = Duration(hours: 1);

  // Validaciones
  static const int minCityNameLength = 2;
  static const int maxCityNameLength = 100;

  // Mensajes
  static const String errorCityNotFound = 'Ciudad no encontrada';
  static const String errorNetworkTimeout = 'Timeout: El servidor tardó demasiado en responder';
  static const String errorNetworkConnection = 'Error de conexión con el servidor';
  static const String errorInvalidCity = 'El nombre de la ciudad no es válido';
  static const String successCitySaved = 'Ciudad guardada en favoritos';
  static const String successCityDeleted = 'Ciudad eliminada de favoritos';

  // Método para imprimir logs si están habilitados
  static void log(String message) {
    if (enableDebugLogs) {
      print('[WeatherApp] $message');
    }
  }

  // Validar nombre de ciudad
  static bool isValidCityName(String name) {
    final trimmed = name.trim();
    return trimmed.length >= minCityNameLength && trimmed.length <= maxCityNameLength;
  }
}
