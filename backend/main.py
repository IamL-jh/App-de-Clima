from fastapi import FastAPI, HTTPException
from fastapi.middleware.cors import CORSMiddleware
from pydantic import BaseModel
import httpx
import os
from typing import List, Optional
from database import Database

app = FastAPI(title="Weather API")

# CORS configuration
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

# OpenWeatherMap API configuration
OPENWEATHER_API_KEY = os.getenv("OPENWEATHER_API_KEY")
if not OPENWEATHER_API_KEY:
    raise ValueError("OPENWEATHER_API_KEY environment variable is required")
OPENWEATHER_BASE_URL = "https://api.openweathermap.org/data/2.5/weather"

db = Database()


class CityRequest(BaseModel):
    nombre: str


class CityResponse(BaseModel):
    id: int
    nombre: str


class WeatherResponse(BaseModel):
    ciudad: str
    temperatura: float
    descripcion: str
    icono: str
    temp_min: float
    temp_max: float
    humedad: int


@app.on_event("startup")
def startup():
    """Inicializar conexión a la base de datos"""
    db.connect()
    db.create_tables()
    print("✅ Aplicación iniciada")


@app.on_event("shutdown")
def shutdown():
    """Cerrar conexión a la base de datos"""
    db.disconnect()
    print("❌ Aplicación cerrada")


@app.get("/")
def root():
    """Endpoint raíz de bienvenida"""
    return {"message": "Weather API - OpenWeatherMap + SQLite"}


@app.get("/api/weather/{ciudad}", response_model=WeatherResponse)
async def get_weather(ciudad: str):
    """Obtener el clima de una ciudad desde OpenWeatherMap"""
    try:
        async with httpx.AsyncClient() as client:
            response = await client.get(
                OPENWEATHER_BASE_URL,
                params={
                    "q": ciudad,
                    "appid": OPENWEATHER_API_KEY,
                    "units": "metric",
                    "lang": "es"
                },
                timeout=10.0
            )

            if response.status_code == 404:
                raise HTTPException(status_code=404, detail="Ciudad no encontrada")
            elif response.status_code != 200:
                raise HTTPException(
                    status_code=response.status_code,
                    detail="Error al consultar la API de clima"
                )

            data = response.json()

            return WeatherResponse(
                ciudad=data["name"],
                temperatura=data["main"]["temp"],
                descripcion=data["weather"][0]["description"],
                icono=data["weather"][0]["icon"],
                temp_min=data["main"]["temp_min"],
                temp_max=data["main"]["temp_max"],
                humedad=data["main"]["humidity"]
            )
    except httpx.TimeoutException:
        raise HTTPException(status_code=504, detail="Timeout al consultar el clima")
    except httpx.RequestError as e:
        raise HTTPException(status_code=503, detail=f"Error de conexión: {str(e)}")


@app.get("/api/ciudades", response_model=List[CityResponse])
def get_ciudades():
    """Obtener todas las ciudades favoritas"""
    try:
        ciudades = db.get_ciudades()
        return [CityResponse(id=c["id"], nombre=c["nombre"]) for c in ciudades]
    except Exception as e:
        raise HTTPException(status_code=500, detail=f"Error al obtener ciudades: {str(e)}")


@app.post("/api/ciudades", response_model=CityResponse, status_code=201)
def add_ciudad(city: CityRequest):
    """Agregar una ciudad a favoritos"""
    try:
        nombre_lower = city.nombre.lower().strip()
        if not nombre_lower:
            raise HTTPException(status_code=400, detail="El nombre de la ciudad no puede estar vacío")
        
        ciudad_id = db.add_ciudad(nombre_lower)
        return CityResponse(id=ciudad_id, nombre=nombre_lower)
    except Exception as e:
        raise HTTPException(status_code=500, detail=f"Error al agregar ciudad: {str(e)}")


@app.delete("/api/ciudades/{ciudad_id}")
def delete_ciudad(ciudad_id: int):
    """Eliminar una ciudad de favoritos"""
    try:
        deleted = db.delete_ciudad(ciudad_id)
        if not deleted:
            raise HTTPException(status_code=404, detail="Ciudad no encontrada")
        return {"message": "Ciudad eliminada correctamente", "status": "success"}
    except Exception as e:
        raise HTTPException(status_code=500, detail=f"Error al eliminar ciudad: {str(e)}")


@app.get("/api/ciudades/{nombre}")
def get_ciudad_existe(nombre: str):
    """Verificar si una ciudad está guardada como favorita"""
    try:
        existe = db.ciudad_existe(nombre.lower().strip())
        return {"nombre": nombre, "existe": existe}
    except Exception as e:
        raise HTTPException(status_code=500, detail=f"Error al verificar ciudad: {str(e)}")


@app.get("/health")
def health_check():
    """Health check endpoint"""
    return {"status": "healthy", "mensaje": "API funcionando correctamente"}
