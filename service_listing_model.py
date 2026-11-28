from datetime import datetime, timezone
from sqlalchemy import Column, Integer, String, Text, Boolean, DateTime, ForeignKey
from database import Base, engine


class ServiceListing(Base):
    __tablename__ = "service_listings"

    id = Column(Integer, primary_key=True, index=True)
    provider_id = Column(Integer, ForeignKey("users.id"), nullable=False, index=True)
    category_title = Column(String(100), nullable=False)
    sub_category = Column(String(100), nullable=False)
    name = Column(String(200), nullable=False)
    location = Column(String(200), nullable=False)
    capacity_or_spec = Column(String(200), nullable=False)
    package_name = Column(String(200), nullable=False)
    price = Column(Integer, nullable=False)
    price_unit = Column(String(60), nullable=False, default="per day")
    description = Column(Text, nullable=False)
    is_verified = Column(Boolean, nullable=False, default=True)
    created_at = Column(
        DateTime(timezone=True),
        default=lambda: datetime.now(timezone.utc),
        nullable=False,
    )


Base.metadata.create_all(bind=engine)