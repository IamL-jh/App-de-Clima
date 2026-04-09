# 🚀 Guía Rápida de Inicio

## ⚡ Inicio Rápido (5 minutos)

### Opción A: Con Docker (Recomendado)

```bash
# 1. Ubicarse en la carpeta raíz del proyecto
cd deber5_clima

# 2. Ejecutar Docker Compose
docker-compose up --build

# 3. El backend estará en: http://localhost:8000
# 4. En otra terminal, ejecutar Flutter:
cd frontend
flutter run

# 5. ¡Listo! Busca "Quito" para probar
```

### Opción B: Ejecución Local

#### Terminal 1 - Backend

```bash
cd backend

# Windows
python -m venv venv
venv\Scripts\activate

# Linux/Mac
python3 -m venv venv
source venv/bin/activate

# Todos
pip install -r requirements.txt
uvicorn main:app --reload --host 0.0.0.0 --port 8000
```

#### Terminal 2 - Frontend

```bash
cd frontend
flutter pub get
flutter run
```

---

## 🎯 Primeros pasos en la app

1. **Abre la aplicación**
2. **Escribe una ciudad**: "Quito", "Madrid", "Nueva York"
3. **Presiona "Consultar Clima"**
4. **Verás**: Temperatura, humedad, condiciones
5. **Guarda en favoritos**: Presiona el botón de corazón
6. **Accede después**: Toca la ciudad favorita en la lista

---

## 🔧 Cambiar URL del Backend

**Si el backend NO está en localhost:8000:**

Edita `frontend/lib/services/api_service.dart`:

```dart
// Opción 1: Servidor local en otra máquina
static const String baseUrl = 'http://192.168.1.100:8000';

// Opción 2: Emulador Android
static const String baseUrl = 'http://10.0.2.2:8000';

// Opción 3: Docker en producción
static const String baseUrl = 'http://api.miapp.com:8000';
```

---

## 📱 Usar en Dispositivo Físico

```bash
# 1. Conectar dispositivo
# 2. Obtener su IP local (192.168.x.x)
# 3. Cambiar en api_service.dart:
static const String baseUrl = 'http://192.168.x.x:8000';

# 4. Asegurar que backend está en esa máquina
# 5. Ejecutar:
flutter run
```

---

## 🧪 Ciudades para Probar

- Quito
- Madrid
- Nueva York
- London
- Tokio
- Sydney
- París
- Roma

---

## 🆘 Solucionar Problemas

### Error: "Ciudad no encontrada"
→ Verifica la ortografía, intenta en inglés

### Error: "No se puede conectar"
→ Verifica que el backend esté corriendo
→ Cambia la URL en api_service.dart

### Error: "Timeout"
→ Verifica conexión a internet
→ Verifica que OpenWeatherMap API funciona

### Base de datos corrupta
→ Desinstala y reinstala la app

---

## 📊 Verificar que Backend Funciona

```bash
# Terminal
curl http://localhost:8000/health

# Resultado esperado:
# {"status":"healthy","mensaje":"API funcionando correctamente"}
```

---

## 📁 Estructura de Carpetas Importante

```
├── backend/
│   ├── main.py          ← API endpoints
│   ├── database.py      ← Base de datos
│   └── requirements.txt  ← Dependencias
├── frontend/
│   ├── lib/
│   │   ├── main.dart
│   │   └── screens/
│   │       └── weather_screen.dart   ← UI principal
│   └── pubspec.yaml     ← Dependencias
└── docker-compose.yml   ← Orquestación
```

---

## 💡 Tips

- Presiona Enter en el campo de búsqueda para consultar directamente
- Las ciudades favoritas se sincronizan entre backend y app
- Los datos del clima se guardan localmente en SQLite
- Puedes ver el estado del backend en `/health`

---

## 📞 Contacto / Soporte

Revisa el README.md para documentación completa y endpoints adicionales.

¡A disfrutar! 🌦️
