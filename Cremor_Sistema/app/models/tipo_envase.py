# app/models/tipo_envase.py

from sqlalchemy import Column, Integer, String, Float, Text
# 1. IMPORTA 'relationship'
from sqlalchemy.orm import relationship 
from .base import Base

class TipoEnvase(Base):
    """
    Catálogo de los productos terminados que se fabrican y almacenan en lotes.
    Aunque el nombre es 'TipoEnvase', funciona como el catálogo de Productos Terminados.
    Ej: "Nata 30g", "Nata 50g", "Helado de Chocolate 1L"
    """
    __tablename__ = 'tipo_envase'

    id_tipo_envase = Column(Integer, primary_key=True)
    
    nombre = Column(String, unique=True, nullable=False)
    descripcion_detallada = Column(Text, nullable=True)
    peso_gramos = Column(Float, nullable=True)

    # 2. AÑADE LA RELACIÓN INVERSA
    # El nombre "detalles_lote" debe coincidir con el 'back_populates' de DetalleLote.
    # El 'back_populates' de esta relación ("tipo_envase") debe coincidir con el nombre
    # de la relación en DetalleLote.
    detalles_lote = relationship("DetalleLote", back_populates="tipo_envase")