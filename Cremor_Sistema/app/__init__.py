# app/__init__.py

# Se asume que main.py está dentro de la carpeta 'app' y contiene la instancia de FastAPI
from .main import app

# Importamos todos los módulos de rutas, incluyendo los nuevos
from .routes import (
    persona, 
    vehiculo, 
    rol, 
    leche, 
    asignacion_vc, 
    puesto, 
    registro_entrada_salida,
    reemplazo,
    hora_extra,
    notificacion,
    # Producción Nata
    proceso_nata,
    tipo_envase,
    lote_produccion,
    despachos_produccion,
    # Bodega
    bodega_general,
    vista_bodega,
    # --- NUEVOS MÓDULOS DE PRODUCCIÓN DE HELADOS ---
    produccion_helados,
    catalogo_helados,
)

# La lista __all__ define qué se importa cuando se hace 'from app import *'
__all__ = [
    "app", 
    "persona", 
    "vehiculo", 
    "rol", 
    "leche", 
    "asignacion_vc", 
    "puesto", 
    "registro_entrada_salida",
    "reemplazo",
    "hora_extra",
    "notificacion",
    # Producción Nata
    "proceso_nata",
    "tipo_envase",
    "lote_produccion",
    "despachos_produccion",
    # Bodega
    "bodega_general",
    "vista_bodega",
    # --- AÑADIMOS LOS NUEVOS MÓDULOS A LA EXPORTACIÓN ---
    "produccion_helados",
    "catalogo_helados",
]