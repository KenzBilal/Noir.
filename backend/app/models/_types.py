from sqlalchemy import Float

try:
    from pgvector.sqlalchemy import Vector as _Vector
except Exception:  # pragma: no cover
    # Fallback keeps imports working before pgvector is installed.
    class _Vector(Float):
        def __init__(self, dimensions: int):
            self.dimensions = dimensions
            super().__init__()


Vector = _Vector
