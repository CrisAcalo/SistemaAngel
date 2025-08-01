# app/routes/lote_produccion.py

from fastapi import APIRouter, Depends, HTTPException, status
from sqlalchemy.orm import Session, joinedload
from typing import List

from ..database import get_db
from .. import models, schemas

router = APIRouter(
    prefix="/lotes-produccion",
    tags=["Inventario - Lotes de Producción"]
)

@router.get("/", response_model=List[schemas.LoteProduccion])
def listar_lotes_produccion(skip: int = 0, limit: int = 25, db: Session = Depends(get_db)):
    """
    Obtiene una lista de todos los lotes de producción.
    Cada lote incluye una lista de sus entregas (detalles) a diferentes destinatarios.
    """
    # Usamos `joinedload` para cargar eficientemente los detalles y los envases en una sola consulta.
    # Esto es mucho más rápido que hacer consultas individuales en un bucle.
    lotes = (
        db.query(models.LoteProduccion)
        .options(joinedload(models.LoteProduccion.detalles).joinedload(models.DetalleLote.tipo_envase))
        .order_by(models.LoteProduccion.fecha_produccion.desc())
        .offset(skip)
        .limit(limit)
        .all()
    )
    return lotes

@router.get("/{id_lote}", response_model=schemas.LoteProduccion)
def obtener_lote_produccion(id_lote: int, db: Session = Depends(get_db)):
    """
    Obtiene un lote de producción específico por su ID, con todas sus entregas detalladas.
    """
    lote = (
        db.query(models.LoteProduccion)
        .options(joinedload(models.LoteProduccion.detalles).joinedload(models.DetalleLote.tipo_envase))
        .filter(models.LoteProduccion.id_lote == id_lote)
        .first()
    )
    if not lote:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="Lote de producción no encontrado.")
    return lote

# --- CAMBIO REALIZADO: El endpoint de actualización (PUT) ha sido eliminado ---
# El endpoint `actualizar_lote_produccion` usaba `LoteProduccionUpdate`, que ya no existe.
# La lógica simple de actualizar un solo destinatario ya no es válida en el nuevo modelo
# de múltiples entregas. La creación de lotes y sus detalles ahora se maneja exclusivamente
# a través del endpoint de finalización del proceso de nata.
# Si en el futuro se necesita una funcionalidad para editar una entrega específica,
# se debería crear un nuevo endpoint dedicado para ello (ej: PUT /lotes-produccion/detalles/{id_detalle}).

@router.delete("/{id_lote}", status_code=status.HTTP_204_NO_CONTENT)
def eliminar_lote_produccion(id_lote: int, db: Session = Depends(get_db)):
    """
    Elimina un lote de producción y todas sus entregas asociadas
    (gracias al `cascade` en el modelo).
    """
    db_lote = db.query(models.LoteProduccion).filter(models.LoteProduccion.id_lote == id_lote).first()
    if not db_lote:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="Lote de producción no encontrado.")
    
    db.delete(db_lote)
    db.commit()
    # Para DELETE 204, no se debe devolver ningún cuerpo de respuesta.
    return 