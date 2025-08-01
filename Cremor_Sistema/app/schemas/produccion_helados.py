# app/schemas/produccion_helados.py

from pydantic import BaseModel, Field
from typing import List, Optional
from datetime import datetime

# --- CAMBIO 1: Importamos el PAQUETE 'models' en lugar de clases específicas ---
from .. import models

# --- Schemas para las Fases (Entradas de la API) ---

class IniciarFase1(BaseModel):
    id_persona_responsable: int
    leche_ingresada_litros: float = Field(..., gt=0)

class InsumoConsumido(BaseModel):
    id_articulo: int
    # He renombrado 'cantidad' a 'cantidad_consumida' para que coincida
    # con el schema que diseñamos para la ruta.
    cantidad_consumida: float = Field(..., gt=0, description="Cantidad en la unidad de almacén (ej. KG)")

class FinalizarFase2(BaseModel):
    insumos: List[InsumoConsumido] = Field(..., min_length=1)

class DetalleProduccionHeladoCreate(BaseModel):
    id_producto_helado: int # ID del catálogo de helados
    cantidad: int = Field(..., gt=0)
    destinatario: str

class FinalizarProceso(BaseModel):
    numero_lote: str
    detalles_produccion: List[DetalleProduccionHeladoCreate] = Field(..., min_length=1)


# --- Schemas de Salida (Respuestas de la API) ---

class ConsumoInsumoOut(BaseModel):
    # Este schema es útil si quieres mostrar los insumos consumidos en detalle
    id_articulo: int
    cantidad_consumida: float
    
    # Podrías anidar el nombre del artículo si haces un join en la consulta
    # nombre_articulo: str 

    class Config:
        from_attributes = True

class ProduccionHeladosOut(BaseModel):
    id_produccion: int
    
    # --- CAMBIO 2: Usamos la referencia completa al Enum del modelo ---
    estado: models.produccion_helados.EstadoProduccionHelados
    
    fecha_inicio: datetime
    leche_ingresada_litros: Optional[float] = None
    
    # Es una buena práctica definir el tipo de la lista
    insumos_consumidos: List[ConsumoInsumoOut] = []

    class Config:
        from_attributes = True