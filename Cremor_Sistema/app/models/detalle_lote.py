# app/models/detalle_lote.py

from sqlalchemy import Column, Integer, String, ForeignKey
from sqlalchemy.orm import relationship
from .base import Base

class DetalleLote(Base):
    """
    Representa una entrega específica de un producto dentro de un lote de producción.
    Cada fila es una cantidad de un tipo de envase destinada a un destinatario.
    """
    __tablename__ = 'detalle_lote'
    
    # --- CAMBIO 1: Nueva clave primaria simple ---
    # Se añade un ID único para cada fila, ya que la combinación de lote y envase
    # ya no será única (un mismo envase puede tener varias entregas/destinatarios).
    id_detalle = Column(Integer, primary_key=True, index=True)

    # Las claves foráneas ahora son columnas normales, no parte de la clave primaria.
    id_lote = Column(Integer, ForeignKey('lote_produccion.id_lote'), nullable=False)
    id_tipo_envase = Column(Integer, ForeignKey('tipo_envase.id_tipo_envase'), nullable=False)
    
    # La cantidad de unidades de este envase para esta entrega específica.
    cantidad = Column(Integer, nullable=False)

    # --- CAMBIO 2: El destinatario se añade a este modelo ---
    # Cada entrega tiene su propio destinatario obligatorio.
    destinatario = Column(String, nullable=False)
    
    # --- Relaciones ---
    
    # Relación para navegar desde una Entrega a su Lote principal.
    lote = relationship("LoteProduccion", back_populates="detalles")
    
    # Relación para navegar desde una Entrega a su Tipo de Envase.
    tipo_envase = relationship("TipoEnvase", back_populates="detalles_lote")