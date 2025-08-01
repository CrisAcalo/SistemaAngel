# app/models/catalogo_producto_helado.py (NUEVO)
from sqlalchemy import Column, Integer, String, Float, Text
from sqlalchemy.orm import relationship
from .base import Base

class CatalogoProductoHelado(Base):
    """
    Catálogo exclusivo para los productos finales de helado.
    Ej: "Helado de Fresa 1L", "Paleta de Chocolate", "Vaso de Vainilla 100ml"
    """
    __tablename__ = 'catalogo_producto_helado'

    id_producto_helado = Column(Integer, primary_key=True)
    nombre = Column(String, unique=True, nullable=False)
    descripcion = Column(Text, nullable=True)
    # Por ejemplo, para registrar el volumen o peso
    unidad_descripcion = Column(String, nullable=True) # Ej: "1L", "100ml", "80g"

    # Relación inversa con los detalles de lote de helados
    detalles_lotes_helados = relationship("DetalleLoteHelado", back_populates="producto_helado")