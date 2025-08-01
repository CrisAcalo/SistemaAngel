# app/models/__init__.py

# Primero, importa la Base para que esté disponible en todo el paquete
from .base import Base

# Ahora, importa cada una de tus clases de modelo desde su archivo correspondiente
# para que SQLAlchemy las reconozca.
from .persona import Persona
from .rol import Rol
from .puesto import Puesto
from .vehiculo import Vehiculo
from .asignacion_vc import AsignacionVehiculoConductor
from .bodega_general import ArticuloGeneral, MovimientoBodega
from .detalle_lote import DetalleLote
from .hora_extra import Hora_Extra
from .leche import Leche
from .lote_produccion import LoteProduccion
from .notificacion import Notificacion
from .proceso_nata import ProcesoNata
from .produccion_helados import ProduccionHelados
from .reemplazo import Reemplazo
from .tipo_envase import TipoEnvase
from .despacho_produccion import DespachoProduccion
from .registro_entrada_salida import RegistroEntradaSalida

# --- NUEVOS MODELOS DE PRODUCCIÓN DE HELADOS ---
from .catalogo_producto_helado import CatalogoProductoHelado
from .consumo_insumo_helado import ConsumoInsumoHelado
from .lote_produccion_helado import LoteProduccionHelado
from .detalle_lote_helado import DetalleLoteHelado
from .despacho_produccion_helado import DespachoProduccionHelado


# --- Enums de Módulos ---
# Esto permite que el resto de la app los use directamente desde 'models'.
from .persona import EstadoCivil, Disponibilidad, TipoLicencia, TipoSangre
from .bodega_general import CategoriaArticulo, UnidadMedida
from .despacho_produccion import MotivoDespacho
from .registro_entrada_salida import EstadoAsistencia, TipoTurno
from .hora_extra import TipoRegistroHoraExtra, TipoPagoDia, EstadoHoraExtra
from .reemplazo import TipoReemplazo, EstadoReemplazo

# --- NUEVOS ENUMS DE PRODUCCIÓN DE HELADOS ---
from .produccion_helados import EstadoProduccionHelados