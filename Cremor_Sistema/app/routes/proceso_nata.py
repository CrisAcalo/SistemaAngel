# app/routes/proceso_nata.py

from fastapi import APIRouter, Depends, HTTPException, status
from sqlalchemy.orm import Session
from typing import List
from datetime import datetime
import pytz

from ..database import get_db
from .. import models, schemas

# --- CAMBIO 1: Corregimos los nombres de los schemas importados ---
from ..schemas.proceso_nata import ProcesoNataCreate, ProcesoNataOut
from ..schemas.lote_produccion import ProcesoFinalizarConLote

router = APIRouter(
    prefix="/procesos-nata",
    tags=["Procesos de Nata"]
)
tz = pytz.timezone('America/Guayaquil')

# --- El endpoint de CREAR con los nombres de schema corregidos ---
@router.post("/", response_model=ProcesoNataOut, status_code=status.HTTP_201_CREATED)
def crear_proceso_nata(proceso: ProcesoNataCreate, db: Session = Depends(get_db)): # <-- CAMBIO 2
    persona = db.query(models.Persona).filter(models.Persona.id_persona == proceso.id_persona).first()
    if not persona:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="Persona no encontrada")

    # Opcional: Verificar si ya hay un proceso en progreso
    proceso_existente = db.query(models.ProcesoNata).filter(models.ProcesoNata.estado == "En progreso").first()
    if proceso_existente:
        raise HTTPException(status_code=status.HTTP_400_BAD_REQUEST, detail="Ya existe un proceso de nata en progreso.")

    db_proceso = models.ProcesoNata(
        fecha=datetime.now(tz),
        proceso_x=proceso.proceso_x,
        proceso_y=proceso.proceso_y,
        estado="En progreso",
        leche_ingresada=proceso.leche_ingresada,
        id_persona=proceso.id_persona
    )
    db.add(db_proceso)
    db.commit()
    db.refresh(db_proceso)
    
    # Construimos la respuesta. Es importante que ProcesoNataOut espere 'id_proceso_nata'.
    return {
        "id_proceso_nata": db_proceso.id_proceso_nata,
        "fecha": db_proceso.fecha,
        "proceso_x": db_proceso.proceso_x,
        "proceso_y": db_proceso.proceso_y,
        "estado": db_proceso.estado,
        "leche_ingresada": db_proceso.leche_ingresada,
        "leche_sobrante": db_proceso.leche_sobrante,
        "produccion_kg_resumen": db_proceso.produccion_kg_resumen,
        "nombre_persona": f"{persona.nombres} {persona.apellidos}"
    }


# app/routes/proceso_nata.py

# ... (tus otras importaciones y el inicio del router) ...

# --- CAMBIO REALIZADO: Lógica de finalización actualizada para múltiples destinatarios ---
@router.put("/{id_proceso_nata}/finalizar", response_model=ProcesoNataOut)
def finalizar_proceso_con_lote(
    id_proceso_nata: int,
    datos_lote: schemas.ProcesoFinalizarConLote, # <-- Usa el schema actualizado
    db: Session = Depends(get_db) # <-- Eliminé id_persona, asumimos que el usuario autenticado es el que finaliza. Se puede añadir de nuevo si se obtiene de un token.
):
    # 1. Buscar el proceso
    proceso = db.query(models.ProcesoNata).filter(models.ProcesoNata.id_proceso_nata == id_proceso_nata).first()
    if not proceso:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="Proceso de nata no encontrado")
    if proceso.estado == "Finalizado":
        raise HTTPException(status_code=status.HTTP_400_BAD_REQUEST, detail="Este proceso ya ha sido finalizado.")
    
    # 2. (Opcional) Verificar permisos. Si usas autenticación, aquí compararías el id_persona del token con el del proceso.
    # Por ahora, lo omitimos para simplificar.
    # if proceso.id_persona != id_persona_del_token:
    #     raise HTTPException(status_code=status.HTTP_403_FORBIDDEN, detail="No tienes permiso para finalizar este proceso.")

    # 3. Crear el Lote de Producción (ahora no tiene destinatario)
    nuevo_lote = models.LoteProduccion(
        numero_lote=datos_lote.numero_lote,
        proceso_nata=proceso # Vinculamos el lote con el proceso
    )
    
    total_peso_gramos = 0.0

    # 4. Crear las Entregas (DetalleLote) a partir de los datos del usuario
    for detalle_in in datos_lote.detalles_produccion:
        envase = db.query(models.TipoEnvase).filter(models.TipoEnvase.id_tipo_envase == detalle_in.id_tipo_envase).first()
        if not envase:
            raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail=f"Tipo de envase con ID {detalle_in.id_tipo_envase} no encontrado.")
        
        # Se crea un registro de DetalleLote por cada entrega
        detalle_db = models.DetalleLote(
            cantidad=detalle_in.cantidad,
            destinatario=detalle_in.destinatario, # <-- Se guarda el destinatario de esta entrega
            tipo_envase=envase
        )
        # Se añade esta entrega a la lista de detalles del lote principal
        nuevo_lote.detalles.append(detalle_db)
        
        # 5. Acumular el peso para el resumen, asegurando que el peso no sea nulo
        if envase.peso_gramos:
            total_peso_gramos += envase.peso_gramos * detalle_in.cantidad

    # 6. Actualizar el proceso principal con los datos finales
    proceso.estado = "Finalizado"
    proceso.leche_sobrante = datos_lote.leche_sobrante
    proceso.produccion_kg_resumen = total_peso_gramos / 1000 # Cálculo automático en Kg

    db.add(nuevo_lote)
    db.commit()
    db.refresh(proceso)
    
    # Obtenemos la persona para construir la respuesta
    persona = db.query(models.Persona).filter(models.Persona.id_persona == proceso.id_persona).first()
    if not persona:
        # Esto no debería pasar si la base de datos es consistente, pero es una buena práctica manejarlo.
        nombre_completo_persona = "Desconocido"
    else:
        nombre_completo_persona = f"{persona.nombres} {persona.apellidos}"

    # Construimos la respuesta explícitamente para asegurar que coincide con ProcesoNataOut
    return {
        "id_proceso_nata": proceso.id_proceso_nata,
        "fecha": proceso.fecha,
        "proceso_x": proceso.proceso_x,
        "proceso_y": proceso.proceso_y,
        "estado": proceso.estado,
        "leche_ingresada": proceso.leche_ingresada,
        "leche_sobrante": proceso.leche_sobrante,
        "produccion_kg_resumen": proceso.produccion_kg_resumen,
        "nombre_persona": nombre_completo_persona
    }

# --- Los endpoints de LECTURA con los nombres de schema corregidos ---
@router.get("/ultimo", response_model=ProcesoNataOut) # <-- CAMBIO 4
def obtener_ultimo_proceso_nata(db: Session = Depends(get_db)):
    proceso = db.query(models.ProcesoNata).order_by(models.ProcesoNata.fecha.desc()).first()
    if not proceso:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="No hay procesos de nata registrados")
    
    persona = db.query(models.Persona).filter(models.Persona.id_persona == proceso.id_persona).first()
    return {
        "id_proceso_nata": proceso.id_proceso_nata,
        "fecha": proceso.fecha,
        "proceso_x": proceso.proceso_x,
        "proceso_y": proceso.proceso_y,
        "estado": proceso.estado,
        "leche_ingresada": proceso.leche_ingresada,
        "leche_sobrante": proceso.leche_sobrante,
        "produccion_kg_resumen": proceso.produccion_kg_resumen,
        "nombre_persona": f"{persona.nombres} {persona.apellidos}"
    }

@router.get("/", response_model=List[ProcesoNataOut]) # <-- CAMBIO 5
def listar_procesos_nata(skip: int = 0, limit: int = 6, db: Session = Depends(get_db)):
    procesos = db.query(models.ProcesoNata).order_by(models.ProcesoNata.fecha.desc()).offset(skip).limit(limit).all()
    
    resultado = []
    for proceso in procesos:
        persona = db.query(models.Persona).filter(models.Persona.id_persona == proceso.id_persona).first()
        resultado.append({
            "id_proceso_nata": proceso.id_proceso_nata,
            "fecha": proceso.fecha,
            "proceso_x": proceso.proceso_x,
            "proceso_y": proceso.proceso_y,
            "estado": proceso.estado,
            "leche_ingresada": proceso.leche_ingresada,
            "leche_sobrante": proceso.leche_sobrante,
            "produccion_kg_resumen": proceso.produccion_kg_resumen,
            "nombre_persona": f"{persona.nombres} {persona.apellidos}"
        })
    
    return resultado