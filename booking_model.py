
from sqlalchemy import Column, Integer, String, ForeignKey
from sqlalchemy.orm import relationship
from database import Base


class Booking(Base):
    __tablename__ = "bookings"

    id = Column(Integer, primary_key=True, index=True)

    event_id = Column(
        Integer,
        ForeignKey("events.id"),
        nullable=False
    )
    user_id = Column(Integer, ForeignKey("users.id"), nullable=True)

    customer_name = Column(String(100), nullable=False)

    tickets = Column(Integer, nullable=False, default=1)
    status = Column(
    String(30),
    nullable=False,
    default="Confirmed"
)

    status = Column(String(30), nullable=False, default="Confirmed")

    event = relationship("Event")
