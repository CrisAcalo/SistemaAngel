# app/schemas/lote_produccion.py

from pydantic import BaseModel, Field
from typing import List, Optional
from datetime import datetime
from .tipo_envase import TipoEnvase # Importamos el schema para anidarlo

# --- CAMBIO 1: El schema 'DetalleLote' ahora incluye el destinatario ---
# Se usará para MOSTRAR la información de una entrega ya guardada.
class DetalleLote(BaseModel):
    id_detalle: int
    cantidad: int
    destinatario: str
    tipo_envase: TipoEnvase # Anidamos el schema completo del envase.

    class Config:
        from_attributes = True

# --- CAMBIO 2: 'LoteProduccion' ya no tiene un destinatario ---
# Se usará para MOSTRAR un lote completo con todas sus entregas.
class LoteProduccion(BaseModel):
    id_lote: int
    numero_lote: str
    fecha_produccion: datetime
    id_proceso_nata: int
    detalles: List[DetalleLote] = [] # Incluye la lista de entregas del lote.

    class Config:
        from_attributes = True


# --- Schema ESPECIAL para el endpoint de FINALIZAR PROCESO ---
# Estos son los schemas que definen lo que el usuario ENVÍA a la API.

class DetalleProduccionCreate(BaseModel):
    """
    Define una línea de entrega que envía el usuario.
    Ahora incluye la información del destinatario.
    """
    id_tipo_envase: int
    cantidad: int = Field(..., gt=0, description="La cantidad debe ser mayor a cero.")
    # --- CAMBIO 3: El destinatario se añade aquí ---
    destinatario: str = Field(..., min_length=1, max_length=150, description="El destinatario es requerido para cada entrega.")

class ProcesoFinalizarConLote(BaseModel):
    """
    Este es el schema que usa el endpoint PUT .../finalizar.
    Recibe toda la información necesaria para crear el lote y sus entregas.
    """
    numero_lote: str = Field(..., max_length=50)
    leche_sobrante: Optional[float] = Field(None, ge=0)
    # --- CAMBIO 4: El destinatario se elimina de aquí ---
    # La información de las entregas ahora viene en esta lista.
    detalles_produccion: List[DetalleProduccionCreate] = Field(..., min_length=1)