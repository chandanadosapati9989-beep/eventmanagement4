
from database import engine

try:
    with engine.connect() as connection:
        print("EventSphere connected to PostgreSQL successfully!")
except Exception as error:
    print("Database connection failed:")
    print(error)
