#his table will store:
# The existing user's ID.
# The new email address.
# The hashed OTP.
# The five-minute expiry time.
#Whether the OTP has been used.


from sqlalchemy import Column, Integer, String, DateTime, ForeignKey
from database import Base


class EmailChangeOTP(Base):
    __tablename__ = "email_change_otps"

    id = Column(Integer, primary_key=True, index=True)

    user_id = Column(
        Integer,
        ForeignKey("users.id"),
        nullable=False,
        index=True
    )

    new_email = Column(String(255), nullable=False)

    otp_hash = Column(String(255), nullable=False)

    expires_at = Column(DateTime(timezone=True), nullable=False)

    used = Column(Integer, default=0, nullable=False)
    attempts = Column(Integer, default=0, nullable=False)
