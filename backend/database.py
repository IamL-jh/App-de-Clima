import sqlite3
import os
from typing import List, Dict, Optional
from pathlib import Path


class Database:
    def __init__(self):
        # Crear carpeta de datos si no existe
        self.data_dir = Path("./data")
        self.data_dir.mkdir(exist_ok=True)
        self.db_path = self.data_dir / "weather.db"
        self.connection = None

    def connect(self):
        """Conectar a SQLite"""
        self.connection = sqlite3.connect(str(self.db_path), check_same_thread=False)
        self.connection.row_factory = sqlite3.Row
        print(f"✅ Conectado a SQLite en {self.db_path}")

    def disconnect(self):
        """Desconectar de SQLite"""
        if self.connection:
            self.connection.close()
            print("❌ Desconectado de SQLite")

    def create_tables(self):
        """Crear las tablas necesarias"""
        if not self.connection:
            self.connect()
        
        cursor = self.connection.cursor()
        cursor.execute("""
            CREATE TABLE IF NOT EXISTS ciudades (
                id INTEGER PRIMARY KEY AUTOINCREMENT,
                nombre VARCHAR(100) UNIQUE NOT NULL,
                created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
            )
        """)
        self.connection.commit()
        print("✅ Tablas creadas/verificadas")

    def get_ciudades(self) -> List[Dict]:
        """Obtener todas las ciudades favoritas"""
        if not self.connection:
            self.connect()
        
        cursor = self.connection.cursor()
        cursor.execute(
            "SELECT id, nombre FROM ciudades ORDER BY nombre ASC"
        )
        rows = cursor.fetchall()
        return [dict(row) for row in rows]

    def add_ciudad(self, nombre: str) -> int:
        """Agregar una ciudad a favoritos"""
        if not self.connection:
            self.connect()
        
        cursor = self.connection.cursor()
        try:
            cursor.execute(
                "INSERT INTO ciudades (nombre) VALUES (?)",
                (nombre,)
            )
            self.connection.commit()
            return cursor.lastrowid
        except sqlite3.IntegrityError:
            # Si ya existe, obtener su ID
            cursor.execute(
                "SELECT id FROM ciudades WHERE nombre = ?",
                (nombre,)
            )
            row = cursor.fetchone()
            return row[0] if row else None

    def delete_ciudad(self, ciudad_id: int) -> bool:
        """Eliminar una ciudad de favoritos"""
        if not self.connection:
            self.connect()
        
        cursor = self.connection.cursor()
        cursor.execute(
            "DELETE FROM ciudades WHERE id = ?",
            (ciudad_id,)
        )
        self.connection.commit()
        return cursor.rowcount > 0

    def ciudad_existe(self, nombre: str) -> bool:
        """Verificar si una ciudad existe"""
        if not self.connection:
            self.connect()
        
        cursor = self.connection.cursor()
        cursor.execute(
            "SELECT id FROM ciudades WHERE nombre = ?",
            (nombre,)
        )
        return cursor.fetchone() is not None
