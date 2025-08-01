# seeders/roles_seeder.py (o como lo llames)

from app.database import SessionLocal
from app.models.rol import Rol, NombreRol
from datetime import date
import logging

# Configurar un logger básico para ver mejor los mensajes
logging.basicConfig(level=logging.INFO)
logger = logging.getLogger(__name__)

def run():
    """
    Este script crea los roles iniciales definidos en el Enum NombreRol.
    Es idempotente: si un rol ya existe, simplemente lo omite.
    """
    db = SessionLocal()
    logger.info("Iniciando el seeder de roles...")

    try:
        # Definimos los roles que queremos crear en una lista.
        # Esto hace el código más legible y fácil de mantener.
        roles_a_crear = [
            {'enum': NombreRol.JEFE_NATA, 'departamento': 'Nata'},
            {'enum': NombreRol.JEFE_HELADOS, 'departamento': 'Helados'},
            {'enum': NombreRol.TRABAJADOR_NATA, 'departamento': 'Nata'},
            {'enum': NombreRol.TRABAJADOR_HELADOS, 'departamento': 'Helados'},
            {'enum': NombreRol.SUPERVISOR, 'departamento': 'General'} # Asumimos un departamento general para el supervisor
        ]

        roles_creados_count = 0
        for rol_data in roles_a_crear:
            rol_enum = rol_data['enum']
            
            # 1. Comprobar si el rol ya existe en la base de datos
            rol_existente = db.query(Rol).filter(Rol.nombre_rol == rol_enum).first()

            if rol_existente:
                logger.info(f"El rol '{rol_enum.value}' ya existe. Omitiendo.")
                continue

            # 2. Si no existe, crear el nuevo objeto Rol
            nuevo_rol = Rol(
                nombre_rol=rol_enum,
                descripcion_rol=rol_enum.descripcion,
                departamento=rol_data['departamento'],
                fecha_creacion=date.today(),
                activo=True
            )
            
            # 3. Añadir el nuevo rol a la sesión
            db.add(nuevo_rol)
            roles_creados_count += 1
            logger.info(f"Preparando para crear el rol: '{nuevo_rol.nombre_rol.value}'")
        
        # 4. Confirmar (commit) todos los cambios a la vez
        if roles_creados_count > 0:
            db.commit()
            logger.info(f"Se han creado {roles_creados_count} nuevos roles correctamente.")
        else:
            logger.info("No se crearon nuevos roles, todos existían previamente.")

    except Exception as e:
        logger.error(f"Error durante la creación de roles: {e}")
        db.rollback() # Revertir la transacción en caso de error
    finally:
        logger.info("Cerrando la sesión de la base de datos.")
        db.close()

if __name__ == "__main__":
    run()