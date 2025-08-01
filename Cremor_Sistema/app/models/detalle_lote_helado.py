# app/models/detalle_lote_helado.py (ACTUALIZADO)
from sqlalchemy import Column, Integer, String, ForeignKey
from sqlalchemy.orm import relationship
from .base import Base

class DetalleLoteHelado(Base):
    __tablename__ = 'detalle_lote_helado'
    
    id_detalle_helado = Column(Integer, primary_key=True, index=True)
    id_lote_helado = Column(Integer, ForeignKey('lote_produccion_helado.id_lote_helado'), nullable=False)
    
    # --- CAMBIO CLAVE ---
    # Ahora apunta al nuevo catálogo de helados
    id_producto_helado = Column(Integer, ForeignKey('catalogo_producto_helado.id_producto_helado'), nullable=False)
    
    cantidad = Column(Integer, nullable=False)
    destinatario = Column(String, nullable=False)
    
    lote_helado = relationship("LoteProduccionHelado", back_populates="detalles")
    # La relación ahora se llama 'producto_helado'
    producto_helado = relationship("CatalogoProductoHelado", back_populates="detalles_lotes_helados")