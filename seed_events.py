
from database import SessionLocal
from models import Event

db = SessionLocal()

try:
    existing_events = db.query(Event).count()

    if existing_events == 0:
        events = [
            Event(
                id=1,
                title="Hyderabad Music Festival",
                date="18 October 2026",
                location="Gachibowli, Hyderabad",
                price=799,
                emoji="🎵",
                category="Music",
            ),
            Event(
                id=2,
                title="Tech Innovation Summit",
                date="24 October 2026",
                location="HITEC City, Hyderabad",
                price=499,
                emoji="💻",
                category="Technology",
            ),
            Event(
                id=3,
                title="Campus Cultural Fest",
                date="30 October 2026",
                location="Hyderabad",
                price=0,
                emoji="🎉",
                category="College",
            ),
            Event(
                id=4,
                title="Hyderabad Sports Championship",
                date="5 November 2026",
                location="Gachibowli, Hyderabad",
                price=299,
                emoji="⚽",
                category="Sports",
            ),
        ]

        db.add_all(events)
        db.commit()
        print("Four sample events saved to PostgreSQL!")
    else:
        print(f"Database already contains {existing_events} events.")

finally:
    db.close()
