# app/models/registro_entrada_salida.py

from .base import Base
from enum import Enum
from sqlalchemy import Column, Integer, String, DateTime, Enum as EnumDB, ForeignKey
from sqlalchemy.orm import relationship

# Definición de Enums que pertenecen a este modelo
class EstadoAsistencia(str, Enum):
    PRESENTE = "PRESENTE"
    FINALIZADO = "FINALIZADO"
    AUSENTE = "AUSENTE"
    PERMISO = "PERMISO"
    VACACIONES = "VACACIONES"

class TipoTurno(str, Enum):
    MANANA = "MAÑANA"
    TARDE = "TARDE"
    NOCHE = "NOCHE"
    COMPLETO = "COMPLETO"

# CORRECCIÓN: La clase se llama como se espera en el __init__.py
class RegistroEntradaSalida(Base):
    __tablename__ = "registro_entrada_salida"

    id_registro = Column(Integer, primary_key=True, index=True)
    id_persona = Column(Integer, ForeignKey("persona.id_persona"), nullable=False)
    id_rol = Column(Integer, ForeignKey("rol.id_rol"), nullable=False)
    id_puesto = Column(Integer, ForeignKey("puesto.id_puesto"), nullable=False)
    
    fecha_hora_entrada = Column(DateTime(timezone=True))
    fecha_hora_salida = Column(DateTime(timezone=True), nullable=True)
    
    # El estado usará el Enum definido arriba
    estado = Column(EnumDB(EstadoAsistencia), default=EstadoAsistencia.PRESENTE)
    turno = Column(EnumDB(TipoTurno), nullable=False)
    observaciones = Column(String(255), nullable=True)

    # --- Nota Importante sobre la Relación ---
    # La relación 'persona' usa back_populates="registros_asistencia".
    # Esto significa que en tu modelo 'Persona' (en persona.py) debes tener una relación como esta:
    # registros_asistencia = relationship("RegistroEntradaSalida", back_populates="persona")
    persona = relationship("Persona", back_populates="registros_asistencia")
    rol = relationship("Rol")
    puesto = relationship("Puesto")