# seeders/tipo_envase_seeder.py

from app.database import SessionLocal
from app.models.tipo_envase import TipoEnvase
import logging

logging.basicConfig(level=logging.INFO)
logger = logging.getLogger(__name__)

def run():
    """
    Crea el catálogo de tipos de envase (productos terminados).
    Es idempotente, verificando por el nombre único del envase.
    """
    db = SessionLocal()
    logger.info("Iniciando el seeder de Tipos de Envase...")

    envases_a_crear = [
        {
            "nombre": "Nata 30g",
            "descripcion_detallada": "Envase individual de nata de 30 gramos.",
            "peso_gramos": 30.0
        },
        {
            "nombre": "Nata 50g",
            "descripcion_detallada": "Envase individual de nata de 50 gramos.",
            "peso_gramos": 50.0
        },
        {
            "nombre": "Helado de Vainilla 1L",
            "descripcion_detallada": "Recipiente de 1 litro de helado cremoso de vainilla.",
            "peso_gramos": 900.0  # El peso puede ser diferente al volumen
        },
        {
            "nombre": "Helado de Chocolate 1L",
            "descripcion_detallada": "Recipiente de 1 litro de helado cremoso de chocolate.",
            "peso_gramos": 950.0
        }
    ]

    try:
        creados_count = 0
        for envase_data in envases_a_crear:
            existente = db.query(TipoEnvase).filter(TipoEnvase.nombre == envase_data["nombre"]).first()
            if existente:
                logger.info(f"El tipo de envase '{envase_data['nombre']}' ya existe. Omitiendo.")
                continue

            nuevo_envase = TipoEnvase(**envase_data)
            db.add(nuevo_envase)
            creados_count += 1
            logger.info(f"Preparando para crear el tipo de envase: '{nuevo_envase.nombre}'")

        if creados_count > 0:
            db.commit()
            logger.info(f"Se han creado {creados_count} nuevos tipos de envase.")
        else:
            logger.info("No se crearon nuevos tipos de envase, todos existían previamente.")

    except Exception as e:
        logger.error(f"Error durante la creación de tipos de envase: {e}")
        db.rollback()
    finally:
        db.close()

if __name__ == "__main__":
    run()