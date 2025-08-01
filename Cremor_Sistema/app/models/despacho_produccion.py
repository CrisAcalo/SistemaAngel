# app/models/despacho_produccion.py (NUEVO)
import enum
from datetime import datetime
from sqlalchemy import Column, Integer, DateTime, ForeignKey, Enum as EnumDB, String
from sqlalchemy.orm import relationship
from .base import Base

class MotivoDespacho(str, enum.Enum):
    VENTA = "VENTA"
    MERMA = "MERMA" # Producto dañado o caducado
    MUESTRA = "MUESTRA"
    DEVOLUCION = "DEVOLUCION_PROVEEDOR"
    AJUSTE = "AJUSTE_INVENTARIO"

class DespachoProduccion(Base):
    """Registra cada salida de producto terminado desde un detalle de lote específico."""
    __tablename__ = 'despacho_produccion'

    id_despacho = Column(Integer, primary_key=True)
    
    # Vincula la salida al detalle de lote de origen
    id_detalle_lote = Column(Integer, ForeignKey('detalle_lote.id_detalle'), nullable=False)
    detalle_lote = relationship("DetalleLote")
    
    fecha = Column(DateTime, default=datetime.utcnow)
    cantidad = Column(Integer, nullable=False) # Siempre un número positivo
    motivo = Column(EnumDB(MotivoDespacho), nullable=False)
    
    id_persona_responsable = Column(Integer, ForeignKey('persona.id_persona'), nullable=False)
    persona_responsable = relationship("Persona")

    notas = Column(String, nullable=True)