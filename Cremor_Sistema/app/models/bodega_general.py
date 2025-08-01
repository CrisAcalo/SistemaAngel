# app/models/bodega_general.py (NUEVO)

import enum
from datetime import datetime
from sqlalchemy import Column, Integer, String, Float, DateTime, Enum as EnumDB, ForeignKey
from sqlalchemy.orm import relationship
from .base import Base

# --- Enums para categorizar y medir ---
class CategoriaArticulo(str, enum.Enum):
    MATERIA_PRIMA = "MATERIA_PRIMA"
    INSUMO_PRODUCCION = "INSUMO_PRODUCCION" # Envases, tapas, etiquetas
    INSUMO_LIMPIEZA = "INSUMO_LIMPIEZA"
    OTROS = "OTROS"

class UnidadMedida(str, enum.Enum):
    KG = "Kilogramo"
    GR = "Gramo"
    LT = "Litro"
    ML = "Mililitro"
    UNIDAD = "Unidad"

# --- Modelo 1: El Catálogo de la Bodega General ---
class ArticuloGeneral(Base):
    """
    Catálogo de todos los artículos que no son producto terminado.
    Incluye materias primas, insumos, materiales de limpieza, etc.
    """
    __tablename__ = 'articulo_bodega_general'

    id_articulo = Column(Integer, primary_key=True)
    nombre = Column(String, unique=True, nullable=False)
    descripcion = Column(String)
    categoria = Column(EnumDB(CategoriaArticulo), nullable=False)
    
    # Para manejar la conversión de unidades que mencionaste
    unidad_almacen = Column(EnumDB(UnidadMedida), nullable=False) # Ej: Se almacena en KG
    unidad_consumo = Column(EnumDB(UnidadMedida), nullable=False) # Ej: Se consume en GR

# --- Modelo 2: El Libro de Movimientos de la Bodega General ---
class MovimientoBodega(Base):
    """
    Registra cada entrada (compra) y salida (consumo) de los artículos
    de la bodega general.
    """
    __tablename__ = 'movimiento_bodega_general'

    id_movimiento = Column(Integer, primary_key=True)
    
    id_articulo = Column(Integer, ForeignKey('articulo_bodega_general.id_articulo'), nullable=False)
    articulo = relationship("ArticuloGeneral")

    fecha = Column(DateTime, default=datetime.utcnow)
    
    # Cantidad siempre en la 'unidad_almacen' del artículo.
    # Positiva para entradas, negativa para salidas.
    cantidad = Column(Float, nullable=False)
    
    descripcion = Column(String) # Ej: "Consumo para Lote LOTE-001", "Compra Factura #456"
    id_persona_responsable = Column(Integer, ForeignKey('persona.id_persona'))
    persona_responsable = relationship("Persona")