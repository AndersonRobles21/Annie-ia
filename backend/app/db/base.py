from sqlalchemy import MetaData
from sqlalchemy.orm import DeclarativeBase

# Nombres de restricciones estables: Alembic necesita conocerlos para poder
# modificarlas o borrarlas en migraciones futuras.
NAMING_CONVENTION = {
    "ix": "%(table_name)s_%(column_0_N_name)s_idx",
    "uq": "%(table_name)s_%(column_0_N_name)s_uq",
    "ck": "%(table_name)s_%(constraint_name)s_ck",
    "fk": "%(table_name)s_%(column_0_name)s_fkey",
    "pk": "%(table_name)s_pkey",
}


class Base(DeclarativeBase):
    """Base de los modelos SQLAlchemy."""

    metadata = MetaData(naming_convention=NAMING_CONVENTION)
