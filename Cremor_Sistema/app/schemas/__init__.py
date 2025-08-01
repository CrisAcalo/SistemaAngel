# app/schemas/__init__.py

from .persona import PersonaBase, PersonaCreate, Persona
from .vehiculo import VehiculoBase, VehiculoCreate, Vehiculo
from .rol import RolBase, RolCreate, Rol
from .leche import LecheBase, LecheCreate, Leche
from .asignacion_vc import AsignacionVCBase, AsignacionVCCreate, AsignacionVC
from .persona_auth import LoginCredentials
from .puesto import PuestoBase, PuestoCreate, PuestoUpdate, Puesto
from .registro_entrada_salida import RegistroEntradaCreate, RegistroSalidaUpdate, RegistroEntradaSalida
from .reemplazo import ReemplazoBase, ReemplazoCreate, Reemplazo
from .hora_extra import HoraExtraBase, HoraExtraCreate, HoraExtra
from .notificacion import NotificacionBase, NotificacionCreate, Notificacion

# --- Schemas de Producción de Nata ---
from .proceso_nata import ProcesoNataBase, ProcesoNataCreate, ProcesoNataUpdate, ProcesoNataOut
from .tipo_envase import TipoEnvaseBase, TipoEnvaseCreate, TipoEnvase
# --- CAMBIO AQUÍ: Eliminamos LoteProduccionUpdate ---
from .lote_produccion import LoteProduccion, DetalleLote, ProcesoFinalizarConLote, DetalleProduccionCreate
from .despacho_produccion import DespachoProduccionBase, DespachoProduccionCreate, DespachoProduccion

# --- Schemas de Bodega General ---
from .bodega_general import (
    ArticuloGeneralBase, ArticuloGeneralCreate, ArticuloGeneral,
    MovimientoBodegaBase, MovimientoBodegaCreate, MovimientoBodega
)

# --- NUEVOS SCHEMAS DE PRODUCCIÓN DE HELADOS ---
from .produccion_helados import (
    IniciarFase1, InsumoConsumido, FinalizarFase2, 
    DetalleProduccionHeladoCreate, FinalizarProceso, ProduccionHeladosOut
)
from .catalogo_helados import (
    CatalogoProductoHeladoBase, CatalogoProductoHeladoCreate, CatalogoProductoHelado
)

__all__ = [
    # Schemas existentes
    "PersonaBase", "PersonaCreate", "Persona",
    "VehiculoBase", "VehiculoCreate", "Vehiculo",
    "RolBase", "RolCreate", "Rol",
    "LecheBase", "LecheCreate", "Leche",
    "AsignacionVCBase", "AsignacionVCCreate", "AsignacionVC",
    "LoginCredentials",
    "PuestoBase", "PuestoCreate", "PuestoUpdate", "Puesto",
    "RegistroEntradaCreate", "RegistroSalidaUpdate", "RegistroEntradaSalida",
    "ReemplazoBase", "ReemplazoCreate", "Reemplazo",
    "HoraExtraBase", "HoraExtraCreate", "HoraExtra",
    "NotificacionBase", "NotificacionCreate", "Notificacion",
    
    # Schemas de Producción de Nata
    "ProcesoNataBase", "ProcesoNataCreate", "ProcesoNataUpdate", "ProcesoNataOut",
    "TipoEnvaseBase", "TipoEnvaseCreate", "TipoEnvase",
    # --- CAMBIO AQUÍ: Eliminamos LoteProduccionUpdate de la lista __all__ ---
    "LoteProduccion", "DetalleLote", "ProcesoFinalizarConLote", "DetalleProduccionCreate",
    "DespachoProduccionBase", "DespachoProduccionCreate", "DespachoProduccion",
    
    # Schemas de Bodega General
    "ArticuloGeneralBase", "ArticuloGeneralCreate", "ArticuloGeneral",
    "MovimientoBodegaBase", "MovimientoBodegaCreate", "MovimientoBodega",
    
    # Schemas de Producción de Helados
    "IniciarFase1", "InsumoConsumido", "FinalizarFase2",
    "DetalleProduccionHeladoCreate", "FinalizarProceso", "ProduccionHeladosOut",
    "CatalogoProductoHeladoBase", "CatalogoProductoHeladoCreate", "CatalogoProductoHelado",
]