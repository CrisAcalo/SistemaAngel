# app/schemas/despacho_produccion.py (NUEVO)

from pydantic import BaseModel, Field
from datetime import datetime
from typing import Optional
from ..models.despacho_produccion import MotivoDespacho

class DespachoProduccionBase(BaseModel):
    id_detalle_lote: int
    cantidad: int = Field(..., gt=0, description="La cantidad a despachar debe ser positiva.")
    motivo: MotivoDespacho
    id_persona_responsable: int
    notas: Optional[str] = None

class DespachoProduccionCreate(DespachoProduccionBase):
    pass

class DespachoProduccion(DespachoProduccionBase):
    id_despacho: int
    fecha: datetime
    # Podríamos anidar el detalle del lote si fuera necesario en la respuesta
    # detalle_lote: DetalleLoteSchema 

    class Config:
        from_attributes = True