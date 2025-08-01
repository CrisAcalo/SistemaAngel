# app/models/lote_produccion.py

from datetime import datetime
from sqlalchemy import Column, Integer, String, DateTime, ForeignKey
from sqlalchemy.orm import relationship
from .base import Base

class LoteProduccion(Base):
    """
    Representa un lote de producción, que es la unidad principal de inventario.
    Agrupa todos los envases de una tanda de producción específica.
    El destinatario de la producción ya no se almacena aquí, sino en los detalles del lote.
    """
    __tablename__ = 'lote_produccion'
    
    id_lote = Column(Integer, primary_key=True)
    numero_lote = Column(String, unique=True, index=True, nullable=False)
    fecha_produccion = Column(DateTime, default=datetime.utcnow)
    
    # --- CAMBIO REALIZADO ---
    # La columna 'destinatario' ha sido eliminada de este modelo.
    # La información del destinatario ahora se manejará en el modelo DetalleLote.
    
    # Clave foránea que lo vincula al proceso de nata específico.
    id_proceso_nata = Column(Integer, ForeignKey('proceso_nata.id_proceso_nata'))
    
    # --- Relaciones (sin cambios en la definición, pero su significado cambia) ---
    
    # Relación para navegar desde un Lote a su ProcesoNata de origen.
    proceso_nata = relationship("ProcesoNata", back_populates="lotes")
    
    # Relación con los detalles: Un lote contiene una lista de entregas (DetalleLote).
    # `cascade="all, delete-orphan"` asegura que si se borra un lote, se borran todas sus entregas.
    detalles = relationship("DetalleLote", back_populates="lote", cascade="all, delete-orphan")