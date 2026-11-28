from sqlalchemy import Column, Integer, String, ForeignKey
from database import Base


class EventGuest(Base):
    __tablename__ = "event_guests"

    id = Column(Integer, primary_key=True, index=True)
    user_id = Column(Integer, ForeignKey("users.id"), nullable=False, index=True)
    booking_ref = Column(String, nullable=False, index=True)  # e.g., "ES-SRV-1" or "TKT-1"
    guest_name = Column(String, nullable=False)
    guest_phone = Column(String, default="")
    plus_ones = Column(Integer, default=1)
    rsvp_status = Column(String, default="Pending")  # "Pending", "Attending", "Declined"
    invite_code = Column(String, unique=True, index=True)