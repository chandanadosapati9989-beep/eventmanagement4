from datetime import datetime, timezone
from sqlalchemy import Column, Integer, String, Text, DateTime, ForeignKey
from database import Base, engine


class ServiceBooking(Base):
    __tablename__ = "service_bookings"

    id = Column(Integer, primary_key=True, index=True)
    user_id = Column(Integer, ForeignKey("users.id"), nullable=False, index=True)
    vendor_id = Column(String(64), nullable=False)
    vendor_name = Column(String(200), nullable=False)
    category_title = Column(String(100), nullable=False)
    package_name = Column(String(200), nullable=False)
    customer_name = Column(String(150), nullable=False)
    customer_phone = Column(String(30), nullable=False)
    event_date = Column(String(40), nullable=False)
    time_slot = Column(String(60), nullable=False)
    guest_count = Column(Integer, nullable=False, default=1)
    event_location = Column(String(255), nullable=False)
    special_notes = Column(Text, nullable=True)
    total_amount = Column(Integer, nullable=False)
    status = Column(String(40), nullable=False, default="Confirmed")
    created_at = Column(
        DateTime(timezone=True),
        default=lambda: datetime.now(timezone.utc),
        nullable=False,
    )

class PaymentRecord(Base):
    __tablename__ = "payment_records"

    id = Column(Integer, primary_key=True, index=True)
    service_booking_id = Column(Integer, ForeignKey("service_bookings.id"), nullable=False, unique=True)
    payment_method = Column(String(60), nullable=False, default="UPI")
    amount_paid = Column(Integer, nullable=False)
    payment_status = Column(String(40), nullable=False, default="Paid")
    transaction_ref = Column(String(100), nullable=False)
Base.metadata.create_all(bind=engine)