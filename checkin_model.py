from sqlalchemy import Column, Integer, String, DateTime
from sqlalchemy.sql import func
from database import Base

class PassCheckIn(Base):
    __tablename__ = "pass_checkins"

    id = Column(Integer, primary_key=True, index=True)
    pass_code = Column(String, unique=True, index=True, nullable=False)
    holder_name = Column(String, nullable=False)
    event_or_service = Column(String, nullable=False)
    checked_in_at = Column(DateTime(timezone=True), server_default=func.now())