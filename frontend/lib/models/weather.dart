class Weather {
  final String ciudad;
  final double temperatura;
  final String descripcion;
  final String icono;
  final double tempMin;
  final double tempMax;
  final int humedad;

  Weather({
    required this.ciudad,
    required this.temperatura,
    required this.descripcion,
    required this.icono,
    required this.tempMin,
    required this.tempMax,
    required this.humedad,
  });

  factory Weather.fromJson(Map<String, dynamic> json) {
    return Weather(
      ciudad: json['ciudad'],
      temperatura: json['temperatura'].toDouble(),
      descripcion: json['descripcion'],
      icono: json['icono'],
      tempMin: json['temp_min'].toDouble(),
      tempMax: json['temp_max'].toDouble(),
      humedad: json['humedad'],
    );
  }
}
