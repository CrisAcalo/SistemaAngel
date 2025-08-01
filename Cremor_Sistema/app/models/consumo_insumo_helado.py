# app/models/consumo_insumo_helado.py (NUEVO)
from sqlalchemy import Column, Integer, Float, ForeignKey
from sqlalchemy.orm import relationship
from .base import Base

class ConsumoInsumoHelado(Base):
    __tablename__ = 'consumo_insumo_helado'

    id_consumo = Column(Integer, primary_key=True)
    id_produccion_helados = Column(Integer, ForeignKey('produccion_helados.id_produccion'), nullable=False)
    id_articulo = Column(Integer, ForeignKey('articulo_bodega_general.id_articulo'), nullable=False)
    cantidad_consumida = Column(Float, nullable=False) # En la unidad de almacén del artículo (ej. KG)

    produccion_helado = relationship("ProduccionHelados", back_populates="insumos_consumidos")
    articulo = relationship("ArticuloGeneral")