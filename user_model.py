
from sqlalchemy import Column, Integer, String
from database import Base


class User(Base):                                                       
    __tablename__ = "users"

    id = Column(Integer, primary_key=True, index=True)         
    name = Column(String(100), nullable=False)
    email = Column(String(255), unique=True, index=True, nullable=False)
    password_hash = Column(String(255), nullable=False)
    token_version = Column(Integer, nullable=False, default=0)
    role = Column(String(30), nullable=False, default="customer") #What this does: Allows FastAPI and SQLAlchemy to read and write 'customer', 'provider', or 'admin' on every user record.
