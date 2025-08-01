# seeders/puestos_seeder.py

from app.database import SessionLocal
from app.models.puesto import Puesto # Importamos el modelo Puesto
import logging

# Configurar un logger básico para ver los mensajes
logging.basicConfig(level=logging.INFO)
logger = logging.getLogger(__name__)

def run():
    """
    Este script crea los puestos de trabajo iniciales.
    Es idempotente: si un puesto con la misma descripción ya existe, lo omite.
    """
    db = SessionLocal()
    logger.info("Iniciando el seeder de puestos de trabajo...")

    # Lista de las descripciones de los puestos que queremos crear.
    # Es fácil de modificar y ampliar en el futuro.
    puestos_a_crear = [
        "Operador de Mezcladora",
        "Técnico de Pasteurización",
        "Empacador de Línea de Producción",
        "Control de Calidad"
    ]

    try:
        puestos_creados_count = 0
        # Iteramos sobre la lista de descripciones
        for descripcion_puesto in puestos_a_crear:
            
            # 1. Comprobar si el puesto ya existe por su descripción (campo único)
            puesto_existente = db.query(Puesto).filter(Puesto.descripcion == descripcion_puesto).first()

            if puesto_existente:
                logger.info(f"El puesto '{descripcion_puesto}' ya existe. Omitiendo.")
                continue

            # 2. Si no existe, crear el nuevo objeto Puesto
            nuevo_puesto = Puesto(
                descripcion=descripcion_puesto,
                activo=True  # El valor por defecto es True, pero es buena práctica ser explícito
            )

            # 3. Añadir el nuevo puesto a la sesión
            db.add(nuevo_puesto)
            puestos_creados_count += 1
            logger.info(f"Preparando para crear el puesto: '{descripcion_puesto}'")

        # 4. Confirmar (commit) todos los cambios a la vez en una sola transacción
        if puestos_creados_count > 0:
            db.commit()
            logger.info(f"Se han creado {puestos_creados_count} nuevos puestos correctamente.")
        else:
            logger.info("No se crearon nuevos puestos, todos existían previamente.")

    except Exception as e:
        logger.error(f"Error durante la creación de puestos: {e}")
        db.rollback() # Revertir la transacción si algo sale mal
    finally:
        logger.info("Cerrando la sesión de la base de datos.")
        db.close()

if __name__ == "__main__":
    run()