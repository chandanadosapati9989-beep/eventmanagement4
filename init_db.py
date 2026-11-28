
from database import engine, Base
from models import Event
from booking_model import Booking
from user_model import User
from refresh_token_model import RefreshToken
from password_reset_model import PasswordResetOTP
from email_change_model import EmailChangeOTP
from checkin_model import PassCheckIn
from review_model import VendorReview

Base.metadata.create_all(bind=engine)

print("EventSphere database tables created successfully!")
