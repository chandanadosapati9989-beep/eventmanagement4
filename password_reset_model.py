from sqlalchemy import Column, Integer, String, DateTime, ForeignKey
from database import Base


class PasswordResetOTP(Base):
    __tablename__ = "password_reset_otps"         #all used for This model stores a hashed OTP, its expiry time, and whether it has been used.

    id = Column(Integer, primary_key=True, index=True)

    user_id = Column(
        Integer,
        ForeignKey("users.id"),
        nullable=False,
        index=True
    )

    otp_hash = Column(String(255), nullable=False)

    expires_at = Column(DateTime(timezone=True), nullable=False)

    used = Column(Integer, default=0, nullable=False)
    attempts = Column(Integer, default=0, nullable=False)