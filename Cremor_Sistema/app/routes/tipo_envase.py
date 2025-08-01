# app/routes/tipo_envase.py

from fastapi import APIRouter, Depends, HTTPException, status
from sqlalchemy.orm import Session
from typing import List

from ..database import get_db
from .. import models, schemas

router = APIRouter(
    prefix="/tipos-envase", # <-- CAMBIADO para que coincida con el frontend
    tags=["Tipos de Envase"]
)

@router.post("/", response_model=schemas.TipoEnvase, status_code=status.HTTP_201_CREATED)
def crear_producto_terminado(
    producto: schemas.TipoEnvaseCreate, # El schema sigue usando el nombre TipoEnvase
    db: Session = Depends(get_db)
):
    """
    Crea un nuevo producto terminado en el catálogo.
    Ej: {"nombre": "Nata 30g", "descripcion_detallada": "Nata cremosa en envase de 30 gramos", "peso_gramos": 30.0}
    """
    # --- CAMBIO 2: La verificación de duplicados ahora se hace por el campo 'nombre' ---
    db_producto = db.query(models.TipoEnvase).filter(models.TipoEnvase.nombre == producto.nombre).first()
    if db_producto:
        raise HTTPException(status_code=status.HTTP_400_BAD_REQUEST, detail="Ya existe un producto terminado con ese nombre.")
    
    # Creamos el objeto usando el modelo, que internamente se llama TipoEnvase
    nuevo_producto = models.TipoEnvase(**producto.model_dump())
    db.add(nuevo_producto)
    db.commit()
    db.refresh(nuevo_producto)
    return nuevo_producto

@router.get("/", response_model=List[schemas.TipoEnvase])
def listar_productos_terminados(skip: int = 0, limit: int = 100, db: Session = Depends(get_db)):
    """
    Obtiene una lista de todos los productos terminados disponibles.
    """
    productos = db.query(models.TipoEnvase).offset(skip).limit(limit).all()
    return productos

@router.get("/{id_producto}", response_model=schemas.TipoEnvase)
def obtener_producto_terminado(id_producto: int, db: Session = Depends(get_db)):
    """
    Obtiene un producto terminado específico por su ID.
    """
    # --- CAMBIO 3: El parámetro de ruta ahora es más genérico ---
    db_producto = db.query(models.TipoEnvase).filter(models.TipoEnvase.id_tipo_envase == id_producto).first()
    if not db_producto:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="Producto terminado no encontrado.")
    return db_producto

@router.put("/{id_producto}", response_model=schemas.TipoEnvase)
def actualizar_producto_terminado(
    id_producto: int,
    producto_update: schemas.TipoEnvaseCreate, # Reutilizamos el schema de creación
    db: Session = Depends(get_db)
):
    """
    Actualiza los datos de un producto terminado existente.
    """
    db_producto = db.query(models.TipoEnvase).filter(models.TipoEnvase.id_tipo_envase == id_producto).first()
    if not db_producto:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="Producto terminado no encontrado.")
    
    # --- CAMBIO 4: Actualizamos los campos según el modelo modificado ---
    db_producto.nombre = producto_update.nombre
    db_producto.descripcion_detallada = producto_update.descripcion_detallada
    db_producto.peso_gramos = producto_update.peso_gramos
    
    db.commit()
    db.refresh(db_producto)
    return db_producto

@router.delete("/{id_producto}", status_code=status.HTTP_204_NO_CONTENT)
def eliminar_producto_terminado(id_producto: int, db: Session = Depends(get_db)):
    """
    Elimina un producto terminado. (¡Cuidado! Podría fallar si está en uso en algún lote).
    """
    db_producto = db.query(models.TipoEnvase).filter(models.TipoEnvase.id_tipo_envase == id_producto).first()
    if not db_producto:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="Producto terminado no encontrado.")
    
    db.delete(db_producto)
    db.commit()
    return {"detail": "Producto terminado eliminado"}