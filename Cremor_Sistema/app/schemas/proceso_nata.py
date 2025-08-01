# app/schemas/proceso_nata.py

from datetime import datetime
from pydantic import BaseModel
from typing import Optional

# --- CAMBIO 1: Renombramos la clase base ---
class ProcesoNataBase(BaseModel):
    proceso_x: int
    proceso_y: int
    leche_ingresada: float

# --- CAMBIO 2: Renombramos la clase de creación ---
class ProcesoNataCreate(ProcesoNataBase):
    id_persona: int

# --- CAMBIO 3: Renombramos la clase de actualización ---
# ¡NOTA IMPORTANTE! Este schema va a cambiar drásticamente cuando integremos
# los lotes. Por ahora, solo lo adaptamos al nombre del campo en el modelo.
class ProcesoNataUpdate(BaseModel):
    estado: str
    leche_sobrante: Optional[float] = None
    # El campo ahora coincide con el del modelo: produccion_kg_resumen
    produccion_kg_resumen: float

# --- CAMBIO 4: Renombramos la clase de salida (la que se devuelve al cliente) ---
class ProcesoNataOut(ProcesoNataBase):
    # El ID ahora coincide con el del modelo
    id_proceso_nata: int
    fecha: datetime
    estado: str
    leche_sobrante: Optional[float]
    # El campo de producción ahora coincide con el del modelo
    produccion_kg_resumen: Optional[float]
    nombre_persona: str # Este campo lo construyes tú en la ruta, está perfecto
    
    class Config:
        from_attributes = True # Equivalente a orm_mode = True en Pydantic v2