# app/schemas/tipo_envase.py (ACTUALIZADO)

from pydantic import BaseModel, Field
from typing import Optional

class TipoEnvaseBase(BaseModel):
    # --- CAMBIO ---
    nombre: str = Field(..., max_length=100) # El campo principal ahora es 'nombre'
    descripcion_detallada: Optional[str] = None # Nuevo campo
    peso_gramos: Optional[float] = Field(None, gt=0) # Ahora es opcional

class TipoEnvaseCreate(TipoEnvaseBase):
    pass

class TipoEnvase(TipoEnvaseBase):
    id_tipo_envase: int

    class Config:
        from_attributes = True