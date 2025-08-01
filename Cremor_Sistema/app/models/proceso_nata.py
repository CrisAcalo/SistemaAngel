# app/models/proceso_nata.py

from datetime import datetime
from sqlalchemy import Column, Integer, String, DateTime, Float, ForeignKey
from sqlalchemy.orm import relationship
from .base import Base

class ProcesoNata(Base):
    """
    Representa el proceso específico de producción de nata.
    Esta tabla ha sido renombrada desde 'Proceso' para mayor claridad y especificidad.
    """
    __tablename__ = 'proceso_nata'

    # 1. Clave primaria renombrada para mayor especificidad.
    id_proceso_nata = Column(Integer, primary_key=True, index=True)

    fecha = Column(DateTime, default=datetime.utcnow)
    proceso_x = Column(Integer)
    proceso_y = Column(Integer)
    estado = Column(String) # Ej: "En progreso", "Finalizado"
    leche_ingresada = Column(Float)
    leche_sobrante = Column(Float, nullable=True)

    # 2. El campo 'produccion_kg' se renombra a 'produccion_kg_resumen'.
    # Este campo ya no será ingresado directamente por el usuario, sino que
    # se calculará automáticamente a partir de los lotes de producción.
    produccion_kg_resumen = Column(Float, nullable=True)
    
    # La clave foránea no cambia, sigue apuntando a la tabla 'persona'.
    id_persona = Column(Integer, ForeignKey('persona.id_persona'))
    
    # --- Relaciones ---
    
    # 3. La relación inversa en 'Persona' deberá llamarse 'procesos_nata'.
    persona = relationship("Persona", back_populates="procesos_nata")

    # 4. (Adelanto) Preparamos la relación con la futura tabla 'LoteProduccion'.
    # Un ProcesoNata podrá tener múltiples lotes de producción asociados.
    # El `back_populates` será 'proceso_nata'.
    lotes = relationship("LoteProduccion", back_populates="proceso_nata")

# Nota: La 'class Config' con 'orm_mode = True' pertenece a los schemas de Pydantic,
# no a los modelos de SQLAlchemy, por eso la he eliminado de este archivo.