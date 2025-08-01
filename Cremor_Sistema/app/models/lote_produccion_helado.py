# app/models/lote_produccion_helado.py (NUEVO)
from datetime import datetime
from sqlalchemy import Column, Integer, String, DateTime, ForeignKey
from sqlalchemy.orm import relationship
from .base import Base

class LoteProduccionHelado(Base):
    __tablename__ = 'lote_produccion_helado'
    
    id_lote_helado = Column(Integer, primary_key=True)
    numero_lote = Column(String, unique=True, index=True, nullable=False)
    fecha_produccion = Column(DateTime, default=datetime.utcnow)
    id_produccion_helados = Column(Integer, ForeignKey('produccion_helados.id_produccion'))
    
    produccion_helados = relationship("ProduccionHelados", back_populates="lotes_generados")
    detalles = relationship("DetalleLoteHelado", back_populates="lote_helado", cascade="all, delete-orphan")