import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/app_config.dart';
import '../models/city.dart';
import '../models/weather.dart';

class ApiService {
  // Usar URL del archivo de configuración
  static String get baseUrl => AppConfig.apiBaseUrl;
  static Duration get timeoutDuration =>
      Duration(seconds: AppConfig.httpTimeoutSeconds);

  Future<Weather?> getWeather(String ciudad) async {
    try {
      AppConfig.log('Consultando clima para: $ciudad');
      
      final response = await http.get(
        Uri.parse('$baseUrl/api/weather/$ciudad'),
        headers: {'Content-Type': 'application/json'},
      ).timeout(timeoutDuration);

      if (response.statusCode == 200) {
        AppConfig.log('Clima obtenido exitosamente para: $ciudad');
        return Weather.fromJson(json.decode(response.body));
      } else if (response.statusCode == 404) {
        throw Exception(AppConfig.errorCityNotFound);
      } else {
        throw Exception('Error al obtener el clima: ${response.statusCode}');
      }
    } on TimeoutException catch (_) {
      AppConfig.log('Timeout al obtener clima');
      throw Exception(AppConfig.errorNetworkTimeout);
    } catch (e) {
      AppConfig.log('Error en getWeather: $e');
      rethrow;
    }
  }

  Future<List<City>> getCiudades() async {
    try {
      AppConfig.log('Obteniendo lista de ciudades favoritas');
      
      final response = await http.get(
        Uri.parse('$baseUrl/api/ciudades'),
        headers: {'Content-Type': 'application/json'},
      ).timeout(timeoutDuration);

      if (response.statusCode == 200) {
        List<dynamic> data = json.decode(response.body);
        AppConfig.log('Se obtuvieron ${data.length} ciudades favoritas');
        return data.map((json) => City.fromJson(json)).toList();
      } else {
        throw Exception('Error al obtener ciudades: ${response.statusCode}');
      }
    } on TimeoutException catch (_) {
      AppConfig.log('Timeout al obtener ciudades');
      throw Exception(AppConfig.errorNetworkTimeout);
    } catch (e) {
      AppConfig.log('Error en getCiudades: $e');
      return [];
    }
  }

  Future<City> addCiudad(String nombre) async {
    try {
      if (!AppConfig.isValidCityName(nombre)) {
        throw Exception(AppConfig.errorInvalidCity);
      }

      AppConfig.log('Agregando ciudad a favoritos: $nombre');
      
      final response = await http.post(
        Uri.parse('$baseUrl/api/ciudades'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({'nombre': nombre.toLowerCase()}),
      ).timeout(timeoutDuration);

      if (response.statusCode == 201) {
        AppConfig.log('Ciudad agregada exitosamente: $nombre');
        return City.fromJson(json.decode(response.body));
      } else {
        throw Exception('Error al agregar ciudad: ${response.statusCode}');
      }
    } on TimeoutException catch (_) {
      AppConfig.log('Timeout al agregar ciudad');
      throw Exception(AppConfig.errorNetworkTimeout);
    } catch (e) {
      AppConfig.log('Error en addCiudad: $e');
      rethrow;
    }
  }

  Future<void> deleteCiudad(int id) async {
    try {
      AppConfig.log('Eliminando ciudad con ID: $id');
      
      final response = await http.delete(
        Uri.parse('$baseUrl/api/ciudades/$id'),
        headers: {'Content-Type': 'application/json'},
      ).timeout(timeoutDuration);

      if (response.statusCode != 200) {
        throw Exception('Error al eliminar ciudad: ${response.statusCode}');
      }
      
      AppConfig.log('Ciudad eliminada exitosamente: $id');
    } on TimeoutException catch (_) {
      AppConfig.log('Timeout al eliminar ciudad');
      throw Exception(AppConfig.errorNetworkTimeout);
    } catch (e) {
      AppConfig.log('Error en deleteCiudad: $e');
      rethrow;
    }
  }
}
