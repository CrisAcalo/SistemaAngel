# app/routes/__init__.py

from .persona import router as persona_router
from .vehiculo import router as vehiculo_router
from .rol import router as rol_router
from .leche import router as leche_router
from .asignacion_vc import router as asignacion_vc_router
from .puesto import router as puesto_router
from .registro_entrada_salida import router as registro_es_router
from .reemplazo import router as reemplazo_router
from .hora_extra import router as hora_extra_router
from .notificacion import router as notificacion_router

# --- Routers de Bodega y Producción de Nata ---
from .proceso_nata import router as proceso_nata_router
from .tipo_envase import router as tipo_envase_router # Catálogo Nata
from .lote_produccion import router as lote_produccion_router # Lotes Nata
from .despachos_produccion import router as despachos_produccion_router # Despachos Nata
from .bodega_general import router as bodega_general_router
from .vista_bodega import router as vista_bodega_router

# --- NUEVOS ROUTERS DE PRODUCCIÓN DE HELADOS ---
from .produccion_helados import router as produccion_helados_router # Proceso principal
from .catalogo_helados import router as catalogo_helados_router # Catálogo Helados
# NOTA: Necesitarás crear los siguientes archivos de rutas si quieres gestionar
# los lotes y despachos de helados de forma independiente (recomendado).
# from .lote_produccion_helado import router as lote_produccion_helado_router
# from .despachos_produccion_helado import router as despachos_produccion_helado_router


__all__ = [
    # Routers existentes
    "persona_router", 
    "vehiculo_router", 
    "rol_router",
    "leche_router",
    "asignacion_vc_router",
    "puesto_router",
    "registro_es_router",
    "reemplazo_router",
    "hora_extra_router",
    "notificacion_router",
    
    # Routers Bodega y Nata
    "proceso_nata_router",
    "tipo_envase_router",
    "lote_produccion_router",
    "despachos_produccion_router",
    "bodega_general_router",
    "vista_bodega_router",

    # --- AÑADIMOS LOS NUEVOS ROUTERS DE HELADOS ---
    "produccion_helados_router",
    "catalogo_helados_router",
    # "lote_produccion_helado_router",
    # "despachos_produccion_helado_router",
]