# app/schemas/catalogo_helados.py (NUEVO)

from pydantic import BaseModel, Field
from typing import Optional # <-- Se importa Optional

class CatalogoProductoHeladoBase(BaseModel):
    nombre: str = Field(..., max_length=150)
    descripcion: Optional[str] = None
    unidad_descripcion: Optional[str] = Field(None, max_length=50, description="Ej: 1L, 100ml, 80g")

class CatalogoProductoHeladoCreate(CatalogoProductoHeladoBase):
    pass

class CatalogoProductoHelado(CatalogoProductoHeladoBase):
    id_producto_helado: int

    class Config:
        from_attributes = True