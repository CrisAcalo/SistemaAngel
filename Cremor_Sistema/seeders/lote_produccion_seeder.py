# seeders/lote_produccion_seeder.py

from app.database import SessionLocal
from app.models.lote_produccion import LoteProduccion
from app.models.detalle_lote import DetalleLote
from app.models.tipo_envase import TipoEnvase
from app.models.proceso_nata import ProcesoNata # ¡Necesitas este modelo!
from datetime import datetime
import logging

logging.basicConfig(level=logging.INFO)
logger = logging.getLogger(__name__)

def run():
    """
    Crea un lote de producción de ejemplo, incluyendo sus detalles (DetalleLote).
    Este seeder es más complejo porque ensambla una relación maestro-detalle.
    """
    db = SessionLocal()
    logger.info("Iniciando el seeder de Lote de Producción...")

    # DATOS DE EJEMPLO
    numero_lote_ejemplo = "LOTE-2023-10-26-001"

    try:
        # 1. VERIFICAR QUE EL LOTE NO EXISTA
        lote_existente = db.query(LoteProduccion).filter(
            LoteProduccion.numero_lote == numero_lote_ejemplo
        ).first()
        if lote_existente:
            logger.info(f"El lote '{numero_lote_ejemplo}' ya existe. Omitiendo.")
            return

        # 2. BUSCAR LAS DEPENDENCIAS NECESARIAS
        # Asumimos que existe un ProcesoNata con id=1. ¡Ajusta si es necesario!
        proceso_nata_asociado = db.query(ProcesoNata).filter(ProcesoNata.id_proceso_nata == 1).first()
        
        # Busca los tipos de envase que vamos a incluir en el lote
        envase_nata_30g = db.query(TipoEnvase).filter(TipoEnvase.nombre == "Nata 30g").first()
        envase_nata_50g = db.query(TipoEnvase).filter(TipoEnvase.nombre == "Nata 50g").first()

        # Validación: si falta alguna dependencia, no podemos continuar.
        if not all([proceso_nata_asociado, envase_nata_30g, envase_nata_50g]):
            logger.error("No se encontraron todas las dependencias necesarias "
                         "(ProcesoNata id=1, o envases 'Nata 30g'/'Nata 50g'). "
                         "Asegúrate de ejecutar los seeders previos.")
            return

        # 3. CREAR EL OBJETO "PADRE" (LoteProduccion)
        nuevo_lote = LoteProduccion(
            numero_lote=numero_lote_ejemplo,
            fecha_produccion=datetime.utcnow(),
            destinatario="Bodega Central",
            proceso_nata=proceso_nata_asociado # Asignamos el objeto completo
        )

        # 4. CREAR LOS OBJETOS "HIJOS" (DetalleLote)
        detalle_1 = DetalleLote(
            tipo_envase=envase_nata_30g, # Asignamos el objeto completo
            cantidad=250
        )
        
        detalle_2 = DetalleLote(
            tipo_envase=envase_nata_50g, # Asignamos el objeto completo
            cantidad=150
        )

        # 5. "PEGAR" LOS HIJOS AL PADRE
        # Aquí ocurre la magia de la relación de SQLAlchemy.
        nuevo_lote.detalles.append(detalle_1)
        nuevo_lote.detalles.append(detalle_2)

        # 6. AÑADIR SOLO EL PADRE A LA SESIÓN
        # Gracias a `cascade="all, delete-orphan"`, SQLAlchemy sabe que también
        # debe guardar los objetos `DetalleLote` que están en la lista `detalles`.
        db.add(nuevo_lote)
        db.commit()
        
        logger.info(f"Lote '{nuevo_lote.numero_lote}' y sus {len(nuevo_lote.detalles)} "
                    "detalles han sido creados correctamente.")

    except Exception as e:
        logger.error(f"Error durante la creación del lote de producción: {e}")
        db.rollback()
    finally:
        logger.info("Cerrando la sesión de la base de datos.")
        db.close()


if __name__ == "__main__":
    # ¡Recuerda! Necesitas datos en ProcesoNata y TipoEnvase para que esto funcione.
    run()