# app/main.py

from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware

# --- PASO 1: Configuración de la Base de Datos y Modelos ---
from .database import engine
from .models.base import Base
from . import models # Esto ejecuta models/__init__.py y carga TODOS los modelos

# Crea todas las tablas en la base de datos si no existen
Base.metadata.create_all(bind=engine)


# --- PASO 2: Configuración de la App FastAPI y Routers ---
from .routes import (
    persona_router, vehiculo_router, rol_router, leche_router, asignacion_vc_router,
    puesto_router, registro_es_router, reemplazo_router, hora_extra_router,
    notificacion_router,
    # Routers de Producción de Nata
    proceso_nata_router, tipo_envase_router, lote_produccion_router, despachos_produccion_router,
    # Routers de Bodega
    bodega_general_router, vista_bodega_router,
    # --- NUEVOS ROUTERS DE PRODUCCIÓN DE HELADOS ---
    produccion_helados_router, catalogo_helados_router
)

app = FastAPI(
    title="API Sistema Cremor",
    description="API para la gestión de personal, vehículos y operaciones de Cremor.",
    version="1.3.0" # <- Subimos la versión por la producción de helados
)

# Configuración CORS
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

# --- Registramos todos los routers en la aplicación ---

# Routers Generales
app.include_router(persona_router)
app.include_router(vehiculo_router)
app.include_router(rol_router)
app.include_router(leche_router)
app.include_router(asignacion_vc_router)
app.include_router(puesto_router)
app.include_router(registro_es_router)
app.include_router(reemplazo_router)
app.include_router(hora_extra_router)
app.include_router(notificacion_router)

# Routers de Producción de Nata
app.include_router(proceso_nata_router)
app.include_router(tipo_envase_router)
app.include_router(lote_produccion_router)
app.include_router(despachos_produccion_router)

# Routers de Bodega
app.include_router(bodega_general_router)
app.include_router(vista_bodega_router)

# Routers de Producción de Helados
app.include_router(produccion_helados_router)
app.include_router(catalogo_helados_router)


@app.get("/", tags=["Root"])
def read_root():
    return {"message": "Bienvenido al sistema Cremor"}