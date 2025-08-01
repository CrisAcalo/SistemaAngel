# app/routes/catalogo_helados.py

from fastapi import APIRouter, Depends, HTTPException, status
from sqlalchemy.orm import Session
from typing import List, Optional # <-- CAMBIO 1: Importamos List y Optional
from datetime import datetime    # <-- CAMBIO 2: Importamos datetime

from ..database import get_db
from .. import models, schemas

router = APIRouter(
    prefix="/catalogo-helados",
    tags=["Catálogo de Productos de Helado"]
)

@router.post("/", response_model=schemas.CatalogoProductoHelado, status_code=status.HTTP_201_CREATED)
def crear_producto_helado(
    producto: schemas.CatalogoProductoHeladoCreate, 
    db: Session = Depends(get_db)
):
    """
    Crea un nuevo producto de helado en el catálogo.
    """
    db_producto = db.query(models.CatalogoProductoHelado).filter(models.CatalogoProductoHelado.nombre == producto.nombre).first()
    if db_producto:
        raise HTTPException(status_code=status.HTTP_400_BAD_REQUEST, detail="Ya existe un producto de helado con ese nombre.")
    
    nuevo_producto = models.CatalogoProductoHelado(**producto.model_dump())
    db.add(nuevo_producto)
    db.commit()
    db.refresh(nuevo_producto)
    return nuevo_producto

@router.get("/", response_model=List[schemas.CatalogoProductoHelado])
def listar_productos_helado(skip: int = 0, limit: int = 100, db: Session = Depends(get_db)):
    """
    Obtiene una lista de todos los productos de helado disponibles en el catálogo.
    """
    productos = db.query(models.CatalogoProductoHelado).offset(skip).limit(limit).all()
    return productos

@router.get("/{id_producto}", response_model=schemas.CatalogoProductoHelado)
def obtener_producto_helado(id_producto: int, db: Session = Depends(get_db)):
    """
    Obtiene un producto de helado específico por su ID.
    """
    db_producto = db.get(models.CatalogoProductoHelado, id_producto)
    if not db_producto:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="Producto de helado no encontrado.")
    return db_producto

@router.put("/{id_producto}", response_model=schemas.CatalogoProductoHelado)
def actualizar_producto_helado(
    id_producto: int,
    producto_update: schemas.CatalogoProductoHeladoCreate,
    db: Session = Depends(get_db)
):
    """
    Actualiza los datos de un producto de helado existente.
    """
    db_producto = db.get(models.CatalogoProductoHelado, id_producto)
    if not db_producto:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="Producto de helado no encontrado.")
    
    # Actualizar los campos del objeto de la base de datos
    db_producto.nombre = producto_update.nombre
    db_producto.descripcion = producto_update.descripcion
    db_producto.unidad_descripcion = producto_update.unidad_descripcion
    
    db.commit()
    db.refresh(db_producto)
    return db_producto

@router.delete("/{id_producto}", status_code=status.HTTP_204_NO_CONTENT)
def eliminar_producto_helado(id_producto: int, db: Session = Depends(get_db)):
    """
    Elimina un producto de helado del catálogo.
    (¡Cuidado! Podría fallar si está en uso en algún lote).
    """
    db_producto = db.get(models.CatalogoProductoHelado, id_producto)
    if not db_producto:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="Producto de helado no encontrado.")
    
    db.delete(db_producto)
    db.commit()
    return {"detail": "Producto de helado eliminado"}