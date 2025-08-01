# app/routes/produccion_helados.py

from fastapi import APIRouter, Depends, HTTPException, status
from sqlalchemy.orm import Session
from datetime import datetime
from typing import List, Optional # <-- CAMBIO CLAVE: Añadimos 'Optional' aquí

from ..database import get_db
from .. import models, schemas

router = APIRouter(
    prefix="/produccion-helados",
    tags=["Producción de Helados"]
)

def get_proceso_activo(db: Session) -> Optional[models.ProduccionHelados]: # <-- Usamos Optional para el tipo de retorno
    """Función helper para obtener el proceso activo."""
    return db.query(models.ProduccionHelados).filter(
        models.ProduccionHelados.estado.notin_(['FINALIZADO', 'CANCELADO'])
    ).first()

@router.get("/proceso-activo", response_model=Optional[schemas.ProduccionHeladosOut])
def obtener_proceso_activo(db: Session = Depends(get_db)):
    """Busca si hay un proceso de helados que no esté finalizado o cancelado."""
    return get_proceso_activo(db)

# --- FASE 1 ---
@router.post("/iniciar", response_model=schemas.ProduccionHeladosOut, status_code=status.HTTP_201_CREATED)
def iniciar_proceso_helados(datos: schemas.IniciarFase1, db: Session = Depends(get_db)):
    """Inicia el proceso completo de producción de helados (Fase 1)."""
    if get_proceso_activo(db):
        raise HTTPException(status_code=400, detail="Ya hay un proceso de helados activo.")
    
    # Verificar que la persona responsable existe
    persona = db.get(models.Persona, datos.id_persona_responsable)
    if not persona:
        raise HTTPException(status_code=404, detail="La persona responsable no fue encontrada.")

    proceso = models.ProduccionHelados(
        id_persona_responsable=datos.id_persona_responsable,
        leche_ingresada_litros=datos.leche_ingresada_litros,
        estado=models.EstadoProduccionHelados.FASE_1_INICIADA
    )
    db.add(proceso)
    db.commit()
    db.refresh(proceso)
    return proceso

@router.put("/{id_produccion}/finalizar-fase-1", response_model=schemas.ProduccionHeladosOut)
def finalizar_fase_1(id_produccion: int, db: Session = Depends(get_db)):
    """Finaliza la Fase 1 (ingreso de leche) y habilita el inicio de la Fase 2."""
    proceso = db.get(models.ProduccionHelados, id_produccion)
    if not proceso or proceso.estado != models.EstadoProduccionHelados.FASE_1_INICIADA:
        raise HTTPException(status_code=400, detail="El proceso no está en FASE_1_INICIADA.")
    
    proceso.estado = models.EstadoProduccionHelados.FASE_1_FINALIZADA
    proceso.fecha_fin_fase1 = datetime.utcnow()
    db.commit()
    db.refresh(proceso)
    return proceso

# --- FASE 2 ---
@router.put("/{id_produccion}/iniciar-fase-2", response_model=schemas.ProduccionHeladosOut)
def iniciar_fase_2(id_produccion: int, db: Session = Depends(get_db)):
    """Inicia la Fase 2 (mezcla de insumos en la marmita)."""
    proceso = db.get(models.ProduccionHelados, id_produccion)
    if not proceso or proceso.estado != models.EstadoProduccionHelados.FASE_1_FINALIZADA:
        raise HTTPException(status_code=400, detail="Debe finalizar la Fase 1 para iniciar la Fase 2.")
    
    proceso.estado = models.EstadoProduccionHelados.FASE_2_INICIADA
    db.commit()
    db.refresh(proceso)
    return proceso

@router.put("/{id_produccion}/finalizar-fase-2", response_model=schemas.ProduccionHeladosOut)
def finalizar_fase_2(id_produccion: int, datos: schemas.FinalizarFase2, db: Session = Depends(get_db)):
    """Finaliza la Fase 2, registrando el consumo de insumos y restando de la bodega."""
    proceso = db.get(models.ProduccionHelados, id_produccion)
    if not proceso or proceso.estado != models.EstadoProduccionHelados.FASE_2_INICIADA:
        raise HTTPException(status_code=400, detail="El proceso no está en FASE_2_INICIADA.")

    for insumo in datos.insumos:
        # Aquí va la lógica para restar de la Bodega General
        movimiento = models.MovimientoBodega(
            id_articulo=insumo.id_articulo,
            cantidad=-insumo.cantidad_consumida, # Negativo para salida
            descripcion=f"Consumo para producción de helados #{id_produccion}",
            id_persona_responsable=proceso.id_persona_responsable
        )
        db.add(movimiento)
        # Y también registrar el consumo específico para este proceso
        consumo_especifico = models.ConsumoInsumoHelado(
            id_produccion_helados=id_produccion,
            id_articulo=insumo.id_articulo,
            cantidad_consumida=insumo.cantidad_consumida
        )
        db.add(consumo_especifico)
    
    proceso.estado = models.EstadoProduccionHelados.FASE_2_FINALIZADA
    proceso.fecha_fin_fase2 = datetime.utcnow()
    db.commit()
    db.refresh(proceso)
    return proceso

# --- FASE 3 Y FINALIZACIÓN ---
@router.put("/{id_produccion}/iniciar-fase-3", response_model=schemas.ProduccionHeladosOut)
def iniciar_fase_3(id_produccion: int, db: Session = Depends(get_db)):
    """Inicia la Fase 3 (producción en máquinas)."""
    proceso = db.get(models.ProduccionHelados, id_produccion)
    if not proceso or proceso.estado != models.EstadoProduccionHelados.FASE_2_FINALIZADA:
        raise HTTPException(status_code=400, detail="Debe finalizar la Fase 2 para iniciar la Fase 3.")
    
    proceso.estado = models.EstadoProduccionHelados.FASE_3_INICIADA
    db.commit()
    db.refresh(proceso)
    return proceso

@router.put("/{id_produccion}/finalizar-proceso", response_model=schemas.ProduccionHeladosOut)
def finalizar_proceso_completo(id_produccion: int, datos: schemas.FinalizarProceso, db: Session = Depends(get_db)):
    """
    Finaliza todo el ciclo de producción, registrando los productos terminados
    en un nuevo lote en la bodega de producción de helados.
    """
    proceso = db.get(models.ProduccionHelados, id_produccion)
    if not proceso or proceso.estado != models.EstadoProduccionHelados.FASE_3_INICIADA:
        raise HTTPException(status_code=400, detail="El proceso no está en FASE_3_INICIADA para ser finalizado.")

    # Crear el lote para el inventario de producto terminado
    nuevo_lote = models.LoteProduccionHelado(
        numero_lote=datos.numero_lote,
        id_produccion_helados=id_produccion
    )
    db.add(nuevo_lote)
    db.flush() # Para obtener el ID del lote antes del commit

    for detalle_in in datos.detalles_produccion:
        # Verificar que el producto de helado existe en el catálogo
        producto_catalogo = db.get(models.CatalogoProductoHelado, detalle_in.id_producto_helado)
        if not producto_catalogo:
            raise HTTPException(status_code=404, detail=f"Producto de helado con ID {detalle_in.id_producto_helado} no encontrado en el catálogo.")
        
        detalle_db = models.DetalleLoteHelado(
            id_lote_helado=nuevo_lote.id_lote_helado,
            id_producto_helado=detalle_in.id_producto_helado,
            cantidad=detalle_in.cantidad,
            destinatario=detalle_in.destinatario
        )
        db.add(detalle_db)

    proceso.estado = models.EstadoProduccionHelados.FINALIZADO
    proceso.fecha_finalizacion_total = datetime.utcnow()
    db.commit()
    db.refresh(proceso)
    return proceso