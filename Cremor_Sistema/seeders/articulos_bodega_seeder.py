# seeders/articulos_bodega_seeder.py

from app.database import SessionLocal
# Importamos los modelos y enums necesarios
from app.models.bodega_general import ArticuloGeneral, CategoriaArticulo, UnidadMedida
import logging

# Configuración del logger
logging.basicConfig(level=logging.INFO)
logger = logging.getLogger(__name__)

def run():
    """
    Este script crea el catálogo inicial de artículos para la bodega general.
    Es idempotente: si un artículo con el mismo nombre ya existe, lo omite.
    """
    db = SessionLocal()
    logger.info("Iniciando el seeder de artículos de bodega general...")

    # Lista de artículos a crear. Estructura clara y fácil de mantener.
    articulos_a_crear = [
        {
            "nombre": "Leche en Polvo 25kg",
            "descripcion": "Leche en polvo entera para producción de helados base.",
            "categoria": CategoriaArticulo.MATERIA_PRIMA,
            "unidad_almacen": UnidadMedida.KG,
            "unidad_consumo": UnidadMedida.KG
        },
        {
            "nombre": "Azúcar Blanca Refinada",
            "descripcion": "Saco de azúcar de 50kg para endulzar.",
            "categoria": CategoriaArticulo.MATERIA_PRIMA,
            "unidad_almacen": UnidadMedida.KG,
            "unidad_consumo": UnidadMedida.GR # Se almacena en KG, pero se usa en gramos
        },
        {
            "nombre": "Envase Plástico 1 Litro",
            "descripcion": "Envase de plástico con tapa para producto terminado.",
            "categoria": CategoriaArticulo.INSUMO_PRODUCCION,
            "unidad_almacen": UnidadMedida.UNIDAD,
            "unidad_consumo": UnidadMedida.UNIDAD
        },
        {
            "nombre": "Detergente Industrial Clorado",
            "descripcion": "Bidón de 20 litros para limpieza de maquinaria.",
            "categoria": CategoriaArticulo.INSUMO_LIMPIEZA,
            "unidad_almacen": UnidadMedida.LT,
            "unidad_consumo": UnidadMedida.ML # Se almacena en Litros, pero se usa en mililitros
        },
        {
            "nombre": "Etiquetas Adhesivas Rollo x1000",
            "descripcion": "Rollo de etiquetas con logo de la empresa.",
            "categoria": CategoriaArticulo.INSUMO_PRODUCCION,
            "unidad_almacen": UnidadMedida.UNIDAD, # Se compra por rollo (unidad)
            "unidad_consumo": UnidadMedida.UNIDAD # Se consume por etiqueta (unidad)
        }
    ]

    try:
        articulos_creados_count = 0
        for articulo_data in articulos_a_crear:
            # 1. Comprobar si el artículo ya existe por su nombre (campo único)
            articulo_existente = db.query(ArticuloGeneral).filter(
                ArticuloGeneral.nombre == articulo_data["nombre"]
            ).first()

            if articulo_existente:
                logger.info(f"El artículo '{articulo_data['nombre']}' ya existe. Omitiendo.")
                continue

            # 2. Si no existe, crear el nuevo objeto usando el diccionario
            # El operador ** desempaqueta el diccionario en argumentos de palabra clave
            nuevo_articulo = ArticuloGeneral(**articulo_data)

            # 3. Añadir el nuevo artículo a la sesión
            db.add(nuevo_articulo)
            articulos_creados_count += 1
            logger.info(f"Preparando para crear el artículo: '{nuevo_articulo.nombre}'")

        # 4. Confirmar todos los cambios en una sola transacción
        if articulos_creados_count > 0:
            db.commit()
            logger.info(f"Se han creado {articulos_creados_count} nuevos artículos correctamente.")
        else:
            logger.info("No se crearon nuevos artículos, todos existían previamente.")

    except Exception as e:
        logger.error(f"Error durante la creación de artículos: {e}")
        db.rollback()
    finally:
        logger.info("Cerrando la sesión de la base de datos.")
        db.close()

if __name__ == "__main__":
    run()