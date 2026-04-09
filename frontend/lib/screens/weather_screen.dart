import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../services/database_service.dart';
import '../models/weather.dart';
import '../models/city.dart';

class WeatherScreen extends StatefulWidget {
  const WeatherScreen({super.key});

  @override
  State<WeatherScreen> createState() => _WeatherScreenState();
}

class _WeatherScreenState extends State<WeatherScreen> {
  final TextEditingController _ciudadController = TextEditingController();
  final ApiService _apiService = ApiService();
  final DatabaseService _dbService = DatabaseService();

  Weather? _weather;
  List<City> _ciudadesFavoritas = [];
  bool _cargando = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _cargarCiudadesFavoritas();
  }

  Future<void> _cargarCiudadesFavoritas() async {
    try {
      final ciudades = await _apiService.getCiudades();
      setState(() {
        _ciudadesFavoritas = ciudades;
      });
    } catch (e) {
      print('Error al cargar ciudades: $e');
    }
  }

  Future<void> _consultarClima(String ciudad) async {
    if (ciudad.isEmpty) {
      setState(() {
        _error = 'Por favor ingresa una ciudad';
      });
      return;
    }

    setState(() {
      _cargando = true;
      _error = null;
      _weather = null;
    });

    try {
      final weather = await _apiService.getWeather(ciudad);
      
      // Guardar en base de datos local
      if (weather != null) {
        await _dbService.addCiudadConClima(
          nombre: weather.ciudad,
          temperatura: weather.temperatura,
          descripcion: weather.descripcion,
          icono: weather.icono,
          tempMin: weather.tempMin,
          tempMax: weather.tempMax,
          humedad: weather.humedad,
        );
      }

      setState(() {
        _cargando = false;
        _weather = weather;
      });
    } catch (e) {
      setState(() {
        _cargando = false;
        _error = 'No se pudo obtener el clima: ${e.toString()}';
      });
    }
  }

  Future<void> _guardarEnFavoritos() async {
    if (_weather != null) {
      try {
        await _apiService.addCiudad(_weather!.ciudad);
        await _cargarCiudadesFavoritas();

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Ciudad guardada en favoritos'),
              backgroundColor: Colors.green,
            ),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Error al guardar: ${e.toString()}'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    }
  }

  Future<void> _eliminarCiudad(City ciudad) async {
    try {
      // Eliminar del servidor
      await _apiService.deleteCiudad(ciudad.id);
      
      // Eliminar de la base de datos local
      await _dbService.deleteCiudad(ciudad.nombre);
      
      await _cargarCiudadesFavoritas();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Ciudad eliminada de favoritos'),
            backgroundColor: Colors.orange,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error al eliminar: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('App de Clima'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        elevation: 2,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Campo de búsqueda
            TextField(
              controller: _ciudadController,
              decoration: const InputDecoration(
                labelText: 'Ingresa la Ciudad',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.location_city),
                hintText: 'ej: Quito, Madrid, Nueva York',
              ),
              onSubmitted: (value) => _consultarClima(value),
            ),
            const SizedBox(height: 16),

            // Botón consultar
            ElevatedButton(
              onPressed: () => _consultarClima(_ciudadController.text),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
              child: const Text(
                'Consultar Clima',
                style: TextStyle(fontSize: 16),
              ),
            ),
            const SizedBox(height: 24),

            // Resultado del clima
            if (_cargando)
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(32.0),
                  child: CircularProgressIndicator(),
                ),
              )
            else if (_error != null)
              Card(
                color: Colors.red.shade50,
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Row(
                    children: [
                      const Icon(Icons.error, color: Colors.red),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          _error!,
                          style: const TextStyle(color: Colors.red),
                        ),
                      ),
                    ],
                  ),
                ),
              )
            else if (_weather != null)
              Card(
                elevation: 4,
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                      // Ciudad
                      Row(
                        children: [
                          const Icon(Icons.map, color: Colors.purple),
                          const SizedBox(width: 8),
                          Text(
                            'Ciudad: ${_weather!.ciudad}',
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),

                      // Temperatura principal
                      Text(
                        '${_weather!.temperatura.round()}°C',
                        style: const TextStyle(
                          fontSize: 48,
                          fontWeight: FontWeight.bold,
                          color: Colors.blue,
                        ),
                      ),

                      // Descripción
                      Text(
                        _weather!.descripcion,
                        style: const TextStyle(
                          fontSize: 16,
                          color: Colors.grey,
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Detalles adicionales
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          _buildWeatherDetail(
                            Icons.thermostat,
                            'Min: ${_weather!.tempMin.round()}°C',
                          ),
                          _buildWeatherDetail(
                            Icons.thermostat,
                            'Max: ${_weather!.tempMax.round()}°C',
                          ),
                          _buildWeatherDetail(
                            Icons.water_drop,
                            'Humedad: ${_weather!.humedad}%',
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),

                      // Botón guardar
                      ElevatedButton.icon(
                        onPressed: _guardarEnFavoritos,
                        icon: const Icon(Icons.favorite),
                        label: const Text('Guardar en Favoritos'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.purple.shade100,
                          foregroundColor: Colors.purple.shade900,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 24,
                            vertical: 12,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            const SizedBox(height: 24),

            // Lista de favoritos
            Card(
              color: Colors.amber.shade50,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.star, color: Colors.amber),
                        SizedBox(width: 8),
                        Text(
                          'Ciudades Favoritas',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    if (_ciudadesFavoritas.isEmpty)
                      const Padding(
                        padding: EdgeInsets.all(16.0),
                        child: Text(
                          'No hay ciudades favoritas',
                          style: TextStyle(color: Colors.grey),
                        ),
                      )
                    else
                      ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: _ciudadesFavoritas.length,
                        itemBuilder: (context, index) {
                          final ciudad = _ciudadesFavoritas[index];
                          return Card(
                            margin: const EdgeInsets.symmetric(vertical: 4),
                            child: ListTile(
                              title: Text(
                                ciudad.nombre,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              trailing: IconButton(
                                icon: const Icon(
                                  Icons.delete,
                                  color: Colors.red,
                                ),
                                onPressed: () => _eliminarCiudad(ciudad),
                              ),
                              onTap: () {
                                _ciudadController.text = ciudad.nombre;
                                _consultarClima(ciudad.nombre);
                              },
                            ),
                          );
                        },
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWeatherDetail(IconData icon, String text) {
    return Column(
      children: [
        Icon(icon, size: 20, color: Colors.grey),
        const SizedBox(height: 4),
        Text(
          text,
          style: const TextStyle(fontSize: 12),
        ),
      ],
    );
  }

  @override
  void dispose() {
    _ciudadController.dispose();
    super.dispose();
  }
}

