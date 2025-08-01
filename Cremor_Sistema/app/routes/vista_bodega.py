# app/routes/vista_bodega.py (COMPLETO Y CORREGIDO)

from fastapi import APIRouter, Depends, HTTPException, status
from sqlalchemy.orm import Session
from sqlalchemy import func
from typing import List

from ..database import get_db
from .. import models

router = APIRouter(
    prefix="/vista-bodega",
    tags=["Vista Unificada de Bodega"]
)

@router.get("/stock-total", response_model=dict)
def obtener_stock_unificado(db: Session = Depends(get_db)):
    """
    Obtiene el stock de AMBAS bodegas (Producto Terminado y Bodega General)
    en una sola respuesta, formateada para el frontend.
    """

    # --- 1. Calcular Stock de Bodega General (Sin cambios, esta parte estaba bien) ---
    stock_subquery_general = (
        db.query(
            models.MovimientoBodega.id_articulo,
            func.sum(models.MovimientoBodega.cantidad).label("stock_actual"),
        )
        .group_by(models.MovimientoBodega.id_articulo)
        .subquery()
    )
    resultado_general = (
        db.query(
            models.ArticuloGeneral,
            func.coalesce(stock_subquery_general.c.stock_actual, 0).label("stock_actual"),
        )
        .outerjoin(stock_subquery_general, models.ArticuloGeneral.id_articulo == stock_subquery_general.c.id_articulo)
        .order_by(models.ArticuloGeneral.nombre)
        .all()
    )
    stock_general = [
        {
            "id": articulo.id_articulo, "nombre": articulo.nombre, "tipo": "Articulo General",
            "categoria": articulo.categoria, "stock": stock, "unidad": articulo.unidad_almacen,
        }
        for articulo, stock in resultado_general
    ]

    # --- 2. Calcular Stock de Bodega de Producto Terminado (LÓGICA CORREGIDA) ---

    # Subconsulta para obtener el total PRODUCIDO por producto
    produccion_subquery = db.query(
        models.DetalleLote.id_tipo_envase,
        func.sum(models.DetalleLote.cantidad).label("total_producido")
    ).group_by(models.DetalleLote.id_tipo_envase).subquery()

    # Subconsulta para obtener el total DESPACHADO por producto
    despachos_subquery = db.query(
        models.DetalleLote.id_tipo_envase,
        func.sum(models.DespachoProduccion.cantidad).label("total_despachado")
    ).join(models.DetalleLote, models.DespachoProduccion.id_detalle_lote == models.DetalleLote.id_detalle)\
     .group_by(models.DetalleLote.id_tipo_envase).subquery()

    # Consulta principal que une el catálogo con las dos subconsultas
    resultado_terminado = db.query(
        models.TipoEnvase,
        func.coalesce(produccion_subquery.c.total_producido, 0).label("producido"),
        func.coalesce(despachos_subquery.c.total_despachado, 0).label("despachado")
    ).outerjoin(produccion_subquery, models.TipoEnvase.id_tipo_envase == produccion_subquery.c.id_tipo_envase)\
     .outerjoin(despachos_subquery, models.TipoEnvase.id_tipo_envase == despachos_subquery.c.id_tipo_envase)\
     .order_by(models.TipoEnvase.nombre)\
     .all()

    stock_terminado = []
    for producto, producido, despachado in resultado_terminado:
        stock_actual = producido - despachado
        # Opcional: podrías filtrar aquí si no quieres mostrar productos con stock 0
        # if stock_actual > 0:
        stock_terminado.append({
            "id": producto.id_tipo_envase,
            "nombre": producto.nombre,
            "tipo": "Producto Terminado",
            "categoria": "PRODUCCION",
            "stock": stock_actual,
            "unidad": "UNIDAD",
        })

    # --- 3. Combinar y devolver ---
    return {
        "bodega_general": stock_general,
        "bodega_produccion": stock_terminado
    }


# El endpoint de detalle ya estaba correcto, lo dejamos como está.
@router.get("/stock-produccion/{id_producto_terminado}", response_model=dict)
def obtener_stock_detallado_producto(id_producto_terminado: int, db: Session = Depends(get_db)):
    # ... (este código no necesita cambios)
    # ...
    # Subconsulta para calcular lo ya despachado de cada detalle de lote
    despachos_subquery = db.query(
        models.DespachoProduccion.id_detalle_lote,
        func.sum(models.DespachoProduccion.cantidad).label("total_despachado")
    ).group_by(models.DespachoProduccion.id_detalle_lote).subquery()
    
    # Consulta principal
    resultado_detallado = db.query(
        models.DetalleLote,
        models.LoteProduccion.numero_lote,
        func.coalesce(despachos_subquery.c.total_despachado, 0).label("total_despachado")
    ).join(models.LoteProduccion)\
     .outerjoin(despachos_subquery, models.DetalleLote.id_detalle == despachos_subquery.c.id_detalle_lote)\
     .filter(models.DetalleLote.id_tipo_envase == id_producto_terminado)\
     .all()

    # Formatear la respuesta
    desglose = []
    total_general = 0
    for detalle, numero_lote, despachado in resultado_detallado:
        stock_restante = detalle.cantidad - despachado
        if stock_restante > 0: # Solo mostrar si queda stock
            desglose.append({
                "id_detalle": detalle.id_detalle,
                "numero_lote": numero_lote,
                "destinatario": detalle.destinatario,
                "cantidad_producida": detalle.cantidad,
                "stock_restante": stock_restante,
            })
        total_general += stock_restante

    producto = db.query(models.TipoEnvase).filter(models.TipoEnvase.id_tipo_envase == id_producto_terminado).first()

    return {
        "producto_nombre": producto.nombre if producto else "Desconocido",
        "stock_total": total_general,
        "desglose_por_lote": desglose
    }