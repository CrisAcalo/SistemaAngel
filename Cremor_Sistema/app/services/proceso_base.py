from datetime import datetime
from typing import Optional, List
from sqlalchemy.orm import Session

# --- CAMBIO 1: Importamos los modelos y schemas correctos ---
from ..models.proceso_nata import ProcesoNata
from ..models.lote_produccion import LoteProduccion
from ..models.detalle_lote import DetalleLote
from ..models.tipo_envase import TipoEnvase
from ..schemas.lote_produccion import ProcesoFinalizarConLote # El schema que trae los datos

from ..exceptions.proceso_exceptions import ( # Estos pueden seguir siendo útiles
    ProcesoNoEncontradoError,
    ProcesoEnProgresoError,
    PermisoProcesoError
)
# Probablemente necesites actualizar tu validator también
from ..validators.proceso_validator import ProcesoValidator 

class ProcesoNataService:
    """Clase de servicio para gestionar la lógica de negocio de los procesos de nata."""
    
    def __init__(self, db: Session):
        self.db = db
        # self.validator = ProcesoValidator() # El validator también necesitará cambios

    def obtener_proceso_nata(self, id_proceso_nata: int) -> ProcesoNata:
        """Obtiene un proceso de nata por su ID."""
        # --- CAMBIO 2: Usamos el nuevo modelo y campo de ID ---
        proceso = self.db.query(ProcesoNata).filter(ProcesoNata.id_proceso_nata == id_proceso_nata).first()
        if not proceso:
            raise ProcesoNoEncontradoError(f"No se encontró el proceso de nata con ID {id_proceso_nata}")
        return proceso
    
    def verificar_proceso_en_progreso(self) -> Optional[ProcesoNata]:
        """Verifica si hay un proceso de nata en progreso."""
        # --- CAMBIO 3: Usamos el nuevo modelo ---
        return self.db.query(ProcesoNata).filter(ProcesoNata.estado == "En progreso").first()
    
    def crear_proceso_nata(
        self, 
        id_persona: int,
        proceso_x: int,
        proceso_y: int,
        leche_ingresada: float
    ) -> ProcesoNata:
        """Crea un nuevo proceso de nata."""
        if self.verificar_proceso_en_progreso():
            raise ProcesoEnProgresoError("Ya existe un proceso de nata en progreso")
            
        # Aquí iría la lógica de tu validador si la mantienes
        
        # --- CAMBIO 4: Creamos una instancia de ProcesoNata ---
        nuevo_proceso = ProcesoNata(
            fecha=datetime.now(),
            proceso_x=proceso_x,
            proceso_y=proceso_y,
            estado="En progreso",
            leche_ingresada=leche_ingresada,
            id_persona=id_persona
        )
        
        self.db.add(nuevo_proceso)
        self.db.commit()
        self.db.refresh(nuevo_proceso)
        
        return nuevo_proceso
    
    # --- CAMBIO 5 (¡EL MÁS IMPORTANTE!): Lógica de finalización completamente nueva ---
    def finalizar_proceso_con_lote(
        self,
        id_proceso_nata: int,
        id_persona: int,
        datos_lote: ProcesoFinalizarConLote # Recibimos el objeto Pydantic
    ) -> ProcesoNata:
        """
        Finaliza un proceso de nata, creando su lote de producción y calculando el total.
        """
        proceso = self.obtener_proceso_nata(id_proceso_nata)
        
        if proceso.estado == "Finalizado":
            raise ProcesoEnProgresoError("Este proceso ya ha sido finalizado.")
        
        if proceso.id_persona != id_persona:
            raise PermisoProcesoError("Solo el jefe que inició el proceso puede finalizarlo")
        
        # --- NUEVA LÓGICA DE NEGOCIO ---
        
        # 1. Crear el Lote de Producción
        nuevo_lote = LoteProduccion(
            numero_lote=datos_lote.numero_lote,
            destinatario=datos_lote.destinatario,
            proceso_nata=proceso # Vinculamos al proceso existente
        )

        total_peso_gramos = 0
        
        # 2. Iterar sobre los detalles de producción para crear los DetalleLote
        for detalle_in in datos_lote.detalles_produccion:
            envase = self.db.query(TipoEnvase).filter(TipoEnvase.id_tipo_envase == detalle_in.id_tipo_envase).first()
            if not envase:
                raise ProcesoNoEncontradoError(f"Tipo de envase con ID {detalle_in.id_tipo_envase} no encontrado.") # Puedes crear una excepción más específica
            
            detalle_db = DetalleLote(
                cantidad=detalle_in.cantidad,
                tipo_envase=envase # Vinculamos al tipo de envase
            )
            nuevo_lote.detalles.append(detalle_db)
            
            # 3. Calcular el peso total sobre la marcha
            total_peso_gramos += envase.peso_gramos * detalle_in.cantidad
        
        # 4. Actualizar el proceso principal con el estado y el resumen calculado
        proceso.estado = "Finalizado"
        proceso.leche_sobrante = datos_lote.leche_sobrante
        proceso.produccion_kg_resumen = total_peso_gramos / 1000 # ¡Cálculo automático!

        # 5. Añadir solo el lote. SQLAlchemy se encarga de los detalles gracias a `cascade`.
        self.db.add(nuevo_lote)
        self.db.commit()
        self.db.refresh(proceso)
        
        return proceso