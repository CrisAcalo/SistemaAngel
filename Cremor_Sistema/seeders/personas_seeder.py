# seeders/personas_seeder.py

from app.database import SessionLocal
from app.models.persona import Persona, EstadoCivil, Disponibilidad, TipoLicencia, TipoSangre
from app.models.rol import Rol
from passlib.context import CryptContext
from datetime import date
import logging

# Configurar un logger básico
logging.basicConfig(level=logging.INFO)
logger = logging.getLogger(__name__)

# Hasheo de contraseña
pwd_context = CryptContext(schemes=["bcrypt"], deprecated="auto")
def get_password_hash(password):
    return pwd_context.hash(password)

def run():
    """
    Este script crea una persona para cada rol existente en la base de datos.
    Es idempotente: si una persona con un DNI específico ya existe, la omite.
    """
    db = SessionLocal()
    logger.info("Iniciando el seeder de personas...")

    try:
        # 1. Obtener todos los roles de la base de datos
        roles = db.query(Rol).all()

        if not roles:
            logger.warning("No se encontraron roles en la base de datos. "
                           "Por favor, ejecuta primero el seeder de roles.")
            return

        logger.info(f"Se encontraron {len(roles)} roles. Creando una persona para cada uno...")

        personas_creadas_count = 0
        # 2. Iterar sobre cada rol para crear una persona
        for i, rol in enumerate(roles, start=1):
            # Generar datos únicos para cada persona
            numero_id = f"100000000{i}"
            nombre_rol_limpio = rol.nombre_rol.value.lower().replace("_", ".")
            correo_electronico = f"{nombre_rol_limpio}@empresa.com"
            
            # 3. Comprobar si la persona ya existe
            persona_existente = db.query(Persona).filter(
                Persona.numero_identificacion == numero_id
            ).first()

            if persona_existente:
                logger.info(f"La persona con DNI '{numero_id}' ya existe. Omitiendo.")
                continue

            # Generar nombre y apellido a partir de la descripción del rol
            descripcion_split = rol.descripcion_rol.split(' ')
            nombres_persona = descripcion_split[0]
            apellidos_persona = ' '.join(descripcion_split[1:]) or "Usuario"

            # 4. Crear la nueva instancia de Persona
            nueva_persona = Persona(
                numero_identificacion=numero_id,
                nombres=nombres_persona,
                apellidos=apellidos_persona,
                fecha_nacimiento=date(1990, 5, 15),
                numero_hijos=i % 3,
                tipo_sangre=TipoSangre.O_POSITIVO,
                genero=True if i % 2 == 0 else False,
                direccion=f"Avenida Siempre Viva 74{i}",
                telefono=f"300123456{i}",
                correo=correo_electronico,
                disponibilidad=Disponibilidad.DISPONIBLE,
                estado_civil=EstadoCivil.SOLTERO,
                tipo_licencia=TipoLicencia.C,
                vencimiento_licencia=date(2028, 12, 31),
                antiguedad_conduccion=i,
                # -- CAMBIO APLICADO AQUÍ --
                hashed_password=get_password_hash("miclave123"), 
                id_rol=rol.id_rol,
                fecha_registro=date.today()
            )
            
            db.add(nueva_persona)
            personas_creadas_count += 1
            logger.info(f"Preparando para crear persona '{nombres_persona} {apellidos_persona}' con rol '{rol.nombre_rol.value}'")

        # 5. Confirmar (commit) todos los cambios a la vez
        if personas_creadas_count > 0:
            db.commit()
            logger.info(f"Se han creado {personas_creadas_count} nuevas personas correctamente.")
        else:
            logger.info("No se crearon nuevas personas, todas existían previamente.")

    except Exception as e:
        logger.error(f"Error durante la creación de personas: {e}")
        db.rollback()
    finally:
        logger.info("Cerrando la sesión de la base de datos.")
        db.close()

if __name__ == "__main__":
    run()