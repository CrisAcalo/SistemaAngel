# app/schemas/bodega_general.py (NUEVO)

from pydantic import BaseModel, Field
from datetime import datetime
from typing import Optional
from ..models.bodega_general import CategoriaArticulo, UnidadMedida

# --- Schemas para ArticuloGeneral ---

class ArticuloGeneralBase(BaseModel):
    nombre: str = Field(..., max_length=150)
    descripcion: Optional[str] = None
    categoria: CategoriaArticulo
    unidad_almacen: UnidadMedida
    unidad_consumo: UnidadMedida

class ArticuloGeneralCreate(ArticuloGeneralBase):
    pass

class ArticuloGeneral(ArticuloGeneralBase):
    id_articulo: int

    class Config:
        from_attributes = True

# --- Schemas para MovimientoBodega ---

class MovimientoBodegaBase(BaseModel):
    id_articulo: int
    # La cantidad siempre se registra en la unidad de almacén del artículo.
    # Positiva para entradas, negativa para salidas.
    cantidad: float 
    descripcion: Optional[str] = None
    id_persona_responsable: int

class MovimientoBodegaCreate(MovimientoBodegaBase):
    pass
    
class MovimientoBodega(MovimientoBodegaBase):
    id_movimiento: int
    fecha: datetime
    # Opcional: Anidar el artículo completo en la respuesta
    articulo: ArticuloGeneral

    class Config:
        from_attributes = True