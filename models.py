
from sqlalchemy import Column, Integer, String
from database import Base


class Event(Base):
    __tablename__ = "events"

    id = Column(Integer, primary_key=True, index=True)
    title = Column(String(200), nullable=False)
    date = Column(String(100), nullable=False)
    location = Column(String(200), nullable=False)
    price = Column(Integer, nullable=False, default=0)
    emoji = Column(String(20), nullable=False, default="🎉")
    category = Column(String(50), nullable=False)
