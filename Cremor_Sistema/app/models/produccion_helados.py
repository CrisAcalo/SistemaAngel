# app/models/produccion_helados.py

import enum
from datetime import datetime
from sqlalchemy import Column, Integer, String, DateTime, Float, ForeignKey, Enum as EnumDB
from sqlalchemy.orm import relationship
from .base import Base

class EstadoProduccionHelados(str, enum.Enum):
    FASE_1_INICIADA = "FASE_1_INICIADA"
    FASE_1_FINALIZADA = "FASE_1_FINALIZADA"
    FASE_2_INICIADA = "FASE_2_INICIADA"
    FASE_2_FINALIZADA = "FASE_2_FINALIZADA"
    FASE_3_INICIADA = "FASE_3_INICIADA"
    FINALIZADO = "FINALIZADO"
    CANCELADO = "CANCELADO"

class ProduccionHelados(Base):
    __tablename__ = 'produccion_helados'

    id_produccion = Column(Integer, primary_key=True, index=True)
    fecha_inicio = Column(DateTime, default=datetime.utcnow)
    estado = Column(EnumDB(EstadoProduccionHelados), nullable=False, default=EstadoProduccionHelados.FASE_1_INICIADA)
    id_persona_responsable = Column(Integer, ForeignKey('persona.id_persona'), nullable=False)
    
    # Datos Fase 1
    leche_ingresada_litros = Column(Float, nullable=True)
    fecha_fin_fase1 = Column(DateTime, nullable=True)

    # Datos Fase 2
    fecha_fin_fase2 = Column(DateTime, nullable=True)
    
    # Datos Fase 3 / Finalización
    fecha_finalizacion_total = Column(DateTime, nullable=True)

    # --- RELACIONES ---
    persona_responsable = relationship("Persona")
    insumos_consumidos = relationship("ConsumoInsumoHelado", back_populates="produccion_helado", cascade="all, delete-orphan")
    lotes_generados = relationship("LoteProduccionHelado", back_populates="produccion_helados")

# --- ¡ASEGÚRATE DE BORRAR CUALQUIER OTRA CLASE 'BaseModel' DE ESTE ARCHIVO! ---