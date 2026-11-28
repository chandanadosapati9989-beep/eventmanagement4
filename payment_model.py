from sqlalchemy import Column, Integer, String, Float, DateTime, ForeignKey
from sqlalchemy.sql import func
from database import Base

class Payment(Base):
    __tablename__ = "payments"

    id = Column(Integer, primary_key=True, index=True)
    booking_ref = Column(String, index=True, nullable=False)       # Stores service booking ID/ref
    user_id = Column(Integer, ForeignKey("users.id"), nullable=False)
    order_id = Column(String, unique=True, index=True, nullable=False)
    payment_id = Column(String, unique=True, nullable=True)
    amount = Column(Float, nullable=False)
    currency = Column(String, default="INR")
    method = Column(String, nullable=True)                         # UPI, Card, NetBanking, Wallet
    status = Column(String, default="pending")                     # pending | paid | failed
    created_at = Column(DateTime(timezone=True), server_default=func.now())