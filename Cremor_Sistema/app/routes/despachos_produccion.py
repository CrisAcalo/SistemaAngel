# app/routes/despachos_produccion.py (NUEVO)
from fastapi import APIRouter, Depends, HTTPException, status
from sqlalchemy.orm import Session
from sqlalchemy import func
from typing import List
from ..database import get_db
from .. import models, schemas # Crearemos los schemas a continuación

router = APIRouter(
    prefix="/despachos-produccion",
    tags=["Despachos de Producción"]
)

@router.post("/", response_model=schemas.DespachoProduccion, status_code=status.HTTP_201_CREATED)
def registrar_despacho(despacho: schemas.DespachoProduccionCreate, db: Session = Depends(get_db)):
    """Registra una salida de producto terminado de un lote específico."""
    
    # 1. Buscar el detalle de lote de origen
    detalle_lote = db.query(models.DetalleLote).filter(models.DetalleLote.id_detalle == despacho.id_detalle_lote).first()
    if not detalle_lote:
        raise HTTPException(status_code=404, detail="El detalle de lote de origen no existe.")

    # 2. Calcular el stock disponible para ESE detalle de lote
    total_despachado = db.query(func.sum(models.DespachoProduccion.cantidad)).filter(
        models.DespachoProduccion.id_detalle_lote == despacho.id_detalle_lote
    ).scalar() or 0
    
    stock_disponible = detalle_lote.cantidad - total_despachado
    
    # 3. Validar que no se despache más de lo disponible
    if despacho.cantidad > stock_disponible:
        raise HTTPException(status_code=400, detail=f"No se puede despachar {despacho.cantidad} unidades. Stock disponible en este detalle: {stock_disponible}.")

    # 4. Crear el registro de despacho
    nuevo_despacho = models.DespachoProduccion(**despacho.model_dump())
    db.add(nuevo_despacho)
    db.commit()
    db.refresh(nuevo_despacho)
    return nuevo_despacho