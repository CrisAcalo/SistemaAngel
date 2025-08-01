# app/models/despacho_produccion_helado.py

from datetime import datetime
from sqlalchemy import Column, Integer, DateTime, ForeignKey, String
from sqlalchemy.orm import relationship
from .base import Base
# Importamos el Enum directamente
from .despacho_produccion import MotivoDespacho

class DespachoProduccionHelado(Base):
    __tablename__ = 'despacho_produccion_helado'

    id_despacho_helado = Column(Integer, primary_key=True)
    id_detalle_lote_helado = Column(Integer, ForeignKey('detalle_lote_helado.id_detalle_helado'), nullable=False)
    fecha = Column(DateTime, default=datetime.utcnow)
    cantidad = Column(Integer, nullable=False) # Cantidad de unidades despachadas
    motivo = Column(String, nullable=False) # Podríamos usar EnumDB(MotivoDespacho)
    id_persona_responsable = Column(Integer, ForeignKey('persona.id_persona'), nullable=False)
    notas = Column(String, nullable=True)

    # --- Relaciones ---
    # Le decimos explícitamente a SQLAlchemy qué columna usar para la relación
    detalle_lote_helado = relationship("DetalleLoteHelado", foreign_keys=[id_detalle_lote_helado])
    persona_responsable = relationship("Persona")