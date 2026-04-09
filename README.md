# App de Clima - Flutter + FastAPI + SQLite

Una aplicación móvil en Flutter que consulta el clima de ciudades usando la API de OpenWeatherMap. Incluye funcionalidades para buscar ciudades, visualizar temperatura detallada y guardar ciudades favoritas con persistencia en SQLite.

## Arquitectura del Proyecto

```
deber5_clima/
├── backend/
│   ├── main.py              # API FastAPI
│   ├── database.py          # Gestión de SQLite
│   ├── requirements.txt     # Dependencias Python
│   ├── Dockerfile          # Contenedor backend
│   ├── .env                # Variables de entorno
│   └── data/               # Base de datos SQLite
├── frontend/
│   ├── lib/
│   │   ├── main.dart       # Punto de entrada
│   │   ├── models/
│   │   │   ├── weather.dart
│   │   │   └── city.dart
│   │   ├── screens/
│   │   │   └── weather_screen.dart
│   │   └── services/
│   │       ├── api_service.dart
│   │       └── database_service.dart
│   ├── pubspec.yaml        # Dependencias Flutter
│   └── android/            # Configuración Android
├── docker-compose.yml      # Orquestación de servicios
└── README.md              # Este archivo
```

## Requisitos Previos

### Para desarrollo local:
- **Flutter SDK** 3.6.1 o superior
- **Python** 3.11 o superior
- **Git**

### Para desarrollo con Docker:
- **Docker** versión reciente
- **Docker Compose**



### Ejecución con Docker

```bash
# En la raíz del proyecto
docker-compose up --build

# El backend estará en http://localhost:8000
```


## Uso de la Aplicación

### Buscar Clima
1. Abre la aplicación
2. Escribe el nombre de una ciudad en el campo de búsqueda
3. Presiona "Consultar Clima" o Enter
4. Verás información detallada del clima actual

### Guardar Favoritos
1. Después de consultar una ciudad
2. Presiona el botón "Guardar en Favoritos"
3. La ciudad aparecerá en la sección de favoritos

### Acceder a Favoritos
1. En la sección "Ciudades Favoritas" verás la lista
2. Presiona en una ciudad para ver su clima actualizado
3. Presiona el ícono de eliminación para quitar de favoritos

## Endpoints de la API

### Weather
- **GET** `/api/weather/{ciudad}` - Obtener clima de una ciudad

**Respuesta:**
```json
{
  "ciudad": "Quito",
  "temperatura": 25.5,
  "descripcion": "Cielo despejado",
  "icono": "01d",
  "temp_min": 23.0,
  "temp_max": 28.0,
  "humedad": 65
}
```

### Ciudades Favoritas
- **GET** `/api/ciudades` - Obtener todas las ciudades favoritas
- **POST** `/api/ciudades` - Agregar ciudad a favoritos
- **DELETE** `/api/ciudades/{id}` - Eliminar ciudad de favoritos
- **GET** `/api/ciudades/{nombre}` - Verificar si ciudad es favorita

### Health Check
- **GET** `/health` - Verificar estado del servidor

## Base de Datos Local (SQLite)

### Tabla: ciudades_favoritas

La aplicación Flutter utiliza SQLite local para guardar caché de:
- Nombre de la ciudad
- Temperatura actual
- Descripción del clima
- Temperatura mínima y máxima
- Humedad
- Timestamp de actualización

Ubicación: `/data/databases/weather_app.db` en el dispositivo

## Estructura de Modelos

### Weather
```dart
- ciudad: String
- temperatura: double
- descripcion: String
- icono: String
- tempMin: double
- tempMax: double
- humedad: int
```

### City
```dart
- id: int
- nombre: String
```

## Troubleshooting

### Error: "Ciudad no encontrada"
- Verifica la ortografía del nombre
- Usa el nombre en inglés o idioma local
- Ejemplo: "New York", "Los Angeles"

### Error: "Timeout al consultar el clima"
- Verifica conexión a internet
- Comprueba que la API Key es válida
- Intenta más tarde si hay problemas con OpenWeatherMap

## Dependencias Principales

### Backend
- **fastapi** - Framework web
- **uvicorn** - Servidor ASGI
- **httpx** - Cliente HTTP asincrónico
- **pydantic** - Validación de datos

### Frontend
- **flutter** - Framework de UI
- **http** - Cliente HTTP
- **sqflite** - SQLite para Flutter
- **path_provider** - Acceso a rutas del dispositivo

