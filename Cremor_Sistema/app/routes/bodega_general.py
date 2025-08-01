# app/routes/bodega_general.py (NUEVO)

from fastapi import APIRouter, Depends, HTTPException, status
from sqlalchemy.orm import Session
from sqlalchemy import func
from typing import List

from ..database import get_db
from .. import models, schemas

router = APIRouter(
    prefix="/bodega-general",
    tags=["Bodega General (Materias Primas e Insumos)"]
)

# --- Endpoints para el CATÁLOGO de Artículos ---

@router.post("/articulos", response_model=schemas.ArticuloGeneral, status_code=status.HTTP_201_CREATED)
def crear_articulo(articulo: schemas.ArticuloGeneralCreate, db: Session = Depends(get_db)):
    """Crea un nuevo artículo en el catálogo de la bodega general."""
    db_articulo = db.query(models.ArticuloGeneral).filter(models.ArticuloGeneral.nombre == articulo.nombre).first()
    if db_articulo:
        raise HTTPException(status_code=400, detail="Ya existe un artículo con ese nombre.")
    
    nuevo_articulo = models.ArticuloGeneral(**articulo.model_dump())
    db.add(nuevo_articulo)
    db.commit()
    db.refresh(nuevo_articulo)
    return nuevo_articulo

@router.get("/articulos", response_model=List[schemas.ArticuloGeneral])
def listar_articulos(skip: int = 0, limit: int = 100, db: Session = Depends(get_db)):
    """Lista todos los artículos del catálogo de la bodega general."""
    articulos = db.query(models.ArticuloGeneral).offset(skip).limit(limit).all()
    return articulos

# --- Endpoints para MOVIMIENTOS de Inventario ---

@router.post("/movimientos", response_model=schemas.MovimientoBodega, status_code=status.HTTP_201_CREATED)
def registrar_movimiento(movimiento: schemas.MovimientoBodegaCreate, db: Session = Depends(get_db)):
    """
    Registra una entrada (cantidad > 0) o una salida (cantidad < 0) de un artículo.
    """
    # Verificar que el artículo existe
    db_articulo = db.query(models.ArticuloGeneral).filter(models.ArticuloGeneral.id_articulo == movimiento.id_articulo).first()
    if not db_articulo:
        raise HTTPException(status_code=404, detail=f"Artículo con ID {movimiento.id_articulo} no encontrado.")

    # Verificar que el responsable existe
    db_persona = db.query(models.Persona).filter(models.Persona.id_persona == movimiento.id_persona_responsable).first()
    if not db_persona:
        raise HTTPException(status_code=404, detail=f"Persona responsable con ID {movimiento.id_persona_responsable} no encontrada.")

    nuevo_movimiento = models.MovimientoBodega(**movimiento.model_dump())
    db.add(nuevo_movimiento)
    db.commit()
    db.refresh(nuevo_movimiento)
    return nuevo_movimiento

@router.get("/articulos/{id_articulo}/stock", response_model=dict)
def obtener_stock_articulo(id_articulo: int, db: Session = Depends(get_db)):
    """
    Calcula y devuelve el stock actual de un artículo específico sumando todos sus movimientos.
    """
    db_articulo = db.query(models.ArticuloGeneral).filter(models.ArticuloGeneral.id_articulo == id_articulo).first()
    if not db_articulo:
        raise HTTPException(status_code=404, detail=f"Artículo con ID {id_articulo} no encontrado.")

    stock_total = db.query(func.sum(models.MovimientoBodega.cantidad)).filter(
        models.MovimientoBodega.id_articulo == id_articulo
    ).scalar() or 0.0

    return {
        "id_articulo": db_articulo.id_articulo,
        "nombre": db_articulo.nombre,
        "stock_actual": stock_total,
        "unidad_almacen": db_articulo.unidad_almacen
    }
    

@router.get("/stock-completo", response_model=List[dict])
def obtener_stock_completo(db: Session = Depends(get_db)):
    """
    Obtiene una lista de TODOS los artículos con su stock actual calculado.
    Este es el endpoint principal para la vista de la bodega en el frontend.
    """
    # Subconsulta para calcular el stock de cada artículo
    stock_subquery = (
        db.query(
            models.MovimientoBodega.id_articulo,
            func.sum(models.MovimientoBodega.cantidad).label("stock_actual"),
        )
        .group_by(models.MovimientoBodega.id_articulo)
        .subquery()
    )

    # Consulta principal que une el catálogo de artículos con su stock
    resultado = (
        db.query(
            models.ArticuloGeneral,
            # Usamos coalesce para mostrar 0 si un artículo no tiene movimientos
            func.coalesce(stock_subquery.c.stock_actual, 0).label("stock_actual"),
        )
        .outerjoin(
            stock_subquery,
            models.ArticuloGeneral.id_articulo == stock_subquery.c.id_articulo,
        )
        .order_by(models.ArticuloGeneral.nombre)
        .all()
    )
    
    # Formateamos la respuesta para que sea fácil de usar en el frontend
    stock_list = []
    for articulo, stock in resultado:
        stock_list.append(
            {
                "id_articulo": articulo.id_articulo,
                "nombre": articulo.nombre,
                "descripcion": articulo.descripcion,
                "categoria": articulo.categoria,
                "unidad_almacen": articulo.unidad_almacen,
                "stock_actual": stock,
            }
        )
        
    return stock_list