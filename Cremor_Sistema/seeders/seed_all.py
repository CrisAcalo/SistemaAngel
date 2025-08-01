# seeders/seed_all.py

import logging
from app.database import engine
from app.models.base import Base # Importa la Base para crear las tablas

# --- Importa las funciones 'run' de cada uno de tus seeders ---
# La sintaxis '.' indica una importación relativa dentro del mismo paquete (la carpeta 'seeders')
from . import roles_seeder
from . import puestos_seeder
from . import articulos_bodega_seeder
from . import tipo_envase_seeder
from . import personas_seeder
from . import lote_produccion_seeder

# --- Placeholder para futuros seeders que podrías necesitar ---
# from . import proceso_nata_seeder
# from . import movimientos_bodega_seeder

logging.basicConfig(level=logging.INFO, format='%(asctime)s - %(levelname)s - %(message)s')
logger = logging.getLogger(__name__)

def seed_database():
    """
    Orquesta la ejecución de todos los seeders en el orden correcto de dependencias.
    Este es el único script que necesitas ejecutar para poblar toda la base de datos.
    """
    logger.info("==========================================================")
    logger.info("== INICIANDO EL PROCESO DE SEEDING DE LA BASE DE DATOS ==")
    logger.info("==========================================================")
    
    # OPCIONAL: Crear todas las tablas definidas en los modelos si aún no existen.
    # Es una buena práctica tener esto aquí para asegurar que el schema está listo.
    try:
        logger.info("Verificando y creando tablas si es necesario...")
        Base.metadata.create_all(bind=engine)
        logger.info("¡Tablas verificadas/creadas exitosamente!")
    except Exception as e:
        logger.error(f"Error al crear las tablas de la base de datos: {e}")
        return # Si no se pueden crear las tablas, no tiene sentido continuar.

    # ----------------------------------------------------------------------
    # --- ORDEN DE EJECUCIÓN BASADO EN DEPENDENCIAS ---
    # ----------------------------------------------------------------------
    
    # NIVEL 0: Modelos sin dependencias externas (claves foráneas a otras tablas)
    # Estos pueden ejecutarse en cualquier orden entre ellos.
    
    logger.info("\n--- [NIVEL 0] Ejecutando seeder de Roles ---")
    roles_seeder.run()
    
    logger.info("\n--- [NIVEL 0] Ejecutando seeder de Puestos ---")
    puestos_seeder.run()
    
    logger.info("\n--- [NIVEL 0] Ejecutando seeder de Artículos de Bodega ---")
    articulos_bodega_seeder.run()
    
    logger.info("\n--- [NIVEL 0] Ejecutando seeder de Tipos de Envase (Producto Terminado) ---")
    tipo_envase_seeder.run()

    # NIVEL 1: Modelos que dependen de los del Nivel 0.
    
    logger.info("\n--- [NIVEL 1] Ejecutando seeder de Personas (depende de Roles) ---")
    personas_seeder.run()
    
    # NIVEL 2+: Modelos que dependen de niveles anteriores.

    # ¡ADVERTENCIA! El seeder 'lote_produccion_seeder' depende de 'ProcesoNata'.
    # Necesitarás crear y ejecutar un 'proceso_nata_seeder.py' aquí si la tabla
    # está vacía, o el siguiente paso fallará.
    # logger.info("\n--- [NIVEL 2] Ejecutando seeder de Proceso Nata (requerido por Lotes) ---")
    # proceso_nata_seeder.run() 
    
    logger.info("\n--- [NIVEL 2] Ejecutando seeder de Lotes de Producción (depende de TipoEnvase y ProcesoNata) ---")
    lote_produccion_seeder.run()

    # Aquí irían otros seeders de niveles superiores, por ejemplo:
    # logger.info("\n--- [NIVEL 2] Ejecutando seeder de Movimientos de Bodega (depende de Articulos y Personas) ---")
    # movimientos_bodega_seeder.run()

    logger.info("\n=======================================================")
    logger.info("== ¡PROCESO DE SEEDING COMPLETADO EXITOSAMENTE! ==")
    logger.info("=======================================================")


if __name__ == "__main__":
    # Para ejecutar este script, sitúate en la carpeta raíz de tu proyecto
    # (la que contiene la carpeta 'seeders') y ejecuta:
    # python -m seeders.seed_all
    seed_database()