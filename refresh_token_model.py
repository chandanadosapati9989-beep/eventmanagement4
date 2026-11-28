
from sqlalchemy import Column, Integer, String, DateTime, ForeignKey
from database import Base


class RefreshToken(Base):
    __tablename__ = "refresh_tokens"

    id = Column(Integer, primary_key=True, index=True)

    user_id = Column(        #user_id: Identifies the token owner.
        Integer,
        ForeignKey("users.id"),
        nullable=False,
        index=True
    )

    token_hash = Column(String(255), nullable=False, unique=True) #token_hash: Stores a hash of the refresh token, not the original token.

    expires_at = Column(DateTime(timezone=True), nullable=False)   #expires_at: Stores its expiration date.

    revoked = Column(Integer, default=0, nullable=False)      #revoked: Indicates whether the token has been revoked.
