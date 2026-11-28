from fastapi import FastAPI, Depends, HTTPException
from fastapi.middleware.cors import CORSMiddleware
from sqlalchemy.orm import Session
from typing import Optional
from sqlalchemy import Column, Integer, String, Text, DateTime, ForeignKey

from database import SessionLocal,get_db
from models import Event
from pydantic import BaseModel,Field, field_validator
from booking_model import Booking
from user_model import User
from service_booking_model import ServiceBooking, PaymentRecord
from notification_model import Notification
from service_listing_model import ServiceListing
from pwdlib import PasswordHash              # securely hash passwords
import jwt
from datetime import datetime, timedelta, timezone
from fastapi.security import HTTPBearer, HTTPAuthorizationCredentials       #create and verify login tokens so users can authenticate.
password_hash = PasswordHash.recommended()
from refresh_token_model import RefreshToken
import hashlib                                       ##This Python library will help us hash refresh tokens securely using SHA-256.
import hmac
import os
from slowapi import Limiter                     #200 – Login successful.
                                                    # 401 – Invalid email or password                                                    
                                                    #429 – Too many requests.
from slowapi.util import get_remote_address       #6th request within one minute: 429 Too Many Requests.
from slowapi.errors import RateLimitExceeded
from slowapi import _rate_limit_exceeded_handler

from fastapi import Request
from fastapi_mail import FastMail, MessageSchema, ConnectionConfig
import secrets    #We'll use secrets to generate unpredictable verification codes.
from password_reset_model import PasswordResetOTP
from email_change_model import EmailChangeOTP
from checkin_model import PassCheckIn
from review_model import VendorReview
from guest_model import EventGuest

SECRET_KEY = os.getenv("SECRET_KEY")   #Security note: Your current SECRET_KEY is a placeholder. Before deploying this app or using real accounts, replace it with a strong secret stored outside your source code.
ALGORITHM = "HS256"

ACCESS_TOKEN_EXPIRE_MINUTES = 30  
REFRESH_TOKEN_EXPIRE_DAYS = 30  #his gives us a 30-day refresh window that we can renew whenever the user is active. The user won't need to log in every 30 minutes.                        
email_config = ConnectionConfig(                     #used when we forgot password 
    MAIL_USERNAME=os.getenv("EMAIL_ADDRESS"),
    MAIL_PASSWORD=os.getenv("EMAIL_PASSWORD"),
    MAIL_FROM=os.getenv("EMAIL_ADDRESS"),
    MAIL_PORT=587,
    MAIL_SERVER="smtp.gmail.com",
    MAIL_STARTTLS=True,
    MAIL_SSL_TLS=False,
    USE_CREDENTIALS=True,
    VALIDATE_CERTS=True,
)
def generate_reset_otp():
    return str(secrets.randbelow(900000) + 100000)           #this generates random otp 6 digits
async def send_reset_email(email: str, otp: str):        #Sends a six-digit verification code.
                                                               #Sends it to the user's email address.
    message = MessageSchema(                               #Uses Gmail SMTP.,- Does not expose your Gmail password.
        subject="EventSphere - Password Reset Verification",
        recipients=[email],
        body=f"""
Hello,

Your EventSphere password reset verification code is:

{otp}

This code is valid for 5 minutes.

If you did not request this, please ignore this email.

Regards,
EventSphere Team
        """,
        subtype="plain",
    )

    fm = FastMail(email_config)
    await fm.send_message(message)
bearer_scheme = HTTPBearer()
def hash_reset_otp(otp: str) -> str:
    return hmac.new(
        SECRET_KEY.encode("utf-8"),
        otp.encode("utf-8"),
        hashlib.sha256
    ).hexdigest()
def hash_refresh_token(token: str) -> str:
    return hashlib.sha256(token.encode("utf-8")).hexdigest()
def create_refresh_token(user_id: int) -> tuple[str, datetime]:  #all is about to keep login upto Sets its 30-day expiration.
    expires_at = datetime.now(timezone.utc) + timedelta(
        days=REFRESH_TOKEN_EXPIRE_DAYS
    )

    token = jwt.encode(
        {
            "sub": str(user_id),
            "exp": expires_at,
            "type": "refresh",
        },
        SECRET_KEY,
        algorithm=ALGORITHM,
    )

    return token, expires_at
app = FastAPI(
    title="EventSphere API",
    description="Backend for the EventSphere app",
    version="1.0.0",
)
limiter = Limiter(key_func=get_remote_address)
app.state.limiter = limiter

app.add_exception_handler(
    RateLimitExceeded,
    _rate_limit_exceeded_handler
)

# Allow the Flutter web app to access the API during local development.
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=False,
    allow_methods=["*"],
    allow_headers=["*"],
)


def get_db():
    db = SessionLocal()
    try:
        yield db
    finally:
        db.close()


def get_current_user(
    credentials: HTTPAuthorizationCredentials = Depends(bearer_scheme),
    db: Session = Depends(get_db)
):
    token = credentials.credentials

    
    try:
        payload = jwt.decode(
            token,
            SECRET_KEY,
            algorithms=[ALGORITHM]
        )

        if payload.get("type") != "access":
            raise HTTPException(
                status_code=401,
                detail="Invalid access token"
            )

        user_id = int(payload.get("sub"))

        user = db.query(User).filter(
            User.id == user_id
        ).first()

        if user is None:
            raise HTTPException(
                status_code=401,
                detail="User not found"
            )

        # Check whether the access token is still valid
        if payload.get("token_version") != user.token_version:
            raise HTTPException(
                status_code=401,
                detail="Session expired. Please login again."
            )

        return user

    except (jwt.InvalidTokenError, TypeError, ValueError):
        raise HTTPException(
            status_code=401,
            detail="Invalid or expired token"
        )
        return user

    except (jwt.InvalidTokenError, TypeError, ValueError):
        raise HTTPException(
            status_code=401,
            detail="Invalid or expired token"
        )


def event_to_dict(event):
    return {
        "id": event.id,
        "title": event.title,
        "date": event.date,
        "location": event.location,
        "price": event.price,
        "emoji": event.emoji,
        "category": event.category,
    }


@app.get("/")
def home():
    return {"message": "Welcome to EventSphere Backend!"}


@app.get("/api/health")
def health_check():
    return {"status": "healthy", "service": "EventSphere API"}


@app.get("/api/events")
def get_events(db: Session = Depends(get_db)):
    events = db.query(Event).order_by(Event.id).all()
    return {"events": [event_to_dict(event) for event in events]}


@app.get("/api/events/{event_id}")
def get_event(event_id: int, db: Session = Depends(get_db)):
    event = db.query(Event).filter(Event.id == event_id).first()

    if event is None:
        return {"error": "Event not found"}

    return event_to_dict(event)

class BookingRequest(BaseModel):
    event_id: int
    customer_name: str = Field(min_length=1, max_length=100)
    tickets: int = Field(ge=1, le=10)

class RegisterRequest(BaseModel):
    name: str
    email: str                         #- Minimum 8 characters.
                                             #- At least one uppercase letter.
                                             # At least one lowercase letter.
                                           #At least one number.
                                  #At least one special character
    password: str
    role: str = "customer"

    @field_validator("password")
    @classmethod
    def validate_password(cls, value):
        if len(value) < 8:
            raise ValueError("Password must contain at least 8 characters")

        if not any(char.isupper() for char in value):
            raise ValueError("Password must contain an uppercase letter")

        if not any(char.islower() for char in value):
            raise ValueError("Password must contain a lowercase letter")

        if not any(char.isdigit() for char in value):
            raise ValueError("Password must contain a number")

        if not any(not char.isalnum() for char in value):
            raise ValueError("Password must contain a special character")

        return value
class LoginRequest(BaseModel):
    email: str = Field(min_length=5, max_length=255)
    password: str = Field(min_length=1, max_length=128)     #This model accepts the user's email and password when they log in.
class ForgotPasswordRequest(BaseModel):
    email: str
class EmailChangeRequest(BaseModel):
    new_email: str               #This model receives the new email address entered in Account Settings.
class VerifyResetOTPRequest(BaseModel):  #Password reset.
    email: str
    otp: str
class ResetPasswordRequest(BaseModel):  #This model will receive the registered email, verified OTP, and new password.
    email: str
    otp: str
    new_password: str
class VerifyEmailChangeRequest(BaseModel):   #Email change.
    otp: str

@app.post("/api/bookings")
def create_booking(
    booking_data: BookingRequest,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user)         #This makes login authentication mandatory when creating a booking.

):
    event = db.query(Event).filter(
        Event.id == booking_data.event_id
    ).first()

    if event is None:
        return {"error": "Event not found"}

    booking = Booking(
    event_id=booking_data.event_id,
    user_id=current_user.id,
    customer_name=booking_data.customer_name.strip(),
    tickets=booking_data.tickets,
    status="Confirmed"
)

    if not booking.customer_name:
        return {"error": "Customer name is required"}

    db.add(booking)
    db.commit()
    db.refresh(booking)

    return {
        "message": "Booking successful!",
        "booking_id": booking.id,
        "event_id": booking.event_id,
        "customer_name": booking.customer_name,
        "tickets": booking.tickets,
        "status": booking.status
    }

@app.get("/api/bookings")
def get_bookings(
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user)
):
    bookings = db.query(Booking).filter(
        Booking.user_id == current_user.id
    ).order_by(Booking.id.desc()).all()

    return {
        "bookings": [
            {
                "booking_id": booking.id,
                "event_id": booking.event_id,
                "customer_name": booking.customer_name,
                "tickets": booking.tickets,
                "status": booking.status,
                "event_title": booking.event.title,
                "event_date": booking.event.date,
                "event_location": booking.event.location,
                "event_price": booking.event.price,
            }
            for booking in bookings
        ]
    }
@app.patch("/api/bookings/{booking_id}/cancel")   #Other users cannot cancel that booking.
def cancel_booking(
    booking_id: int,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user)
):
    booking = db.query(Booking).filter(
        Booking.id == booking_id,
        Booking.user_id == current_user.id
    ).first()

    if booking is None:
        raise HTTPException(
            status_code=404,
            detail="Booking not found"
        )

    if booking.status == "Cancelled":
        return {
            "message": "Booking is already cancelled",
            "booking_id": booking.id,
            "status": booking.status
        }

    booking.status = "Cancelled"
    db.commit()
    db.refresh(booking)

    return {
        "message": "Booking cancelled successfully!",
        "booking_id": booking.id,
        "status": booking.status
    }
@app.post("/api/auth/register")
@limiter.limit("3/minute")     #429 Too Many Requests on the fourth request.
def register_user(
    request: Request,
    user_data: RegisterRequest,
    db: Session = Depends(get_db)
):
    email = user_data.email.strip().lower()
    name = user_data.name.strip()

    if not name:
        return {"error": "Name is required"}

    existing_user = db.query(User).filter(
        User.email == email                          #Checks whether the email is already registered.
    ).first()                                        #Hashes the password before saving it.

    if existing_user:
        return {"error": "Email is already registered"}

    allowed_roles = {"customer", "provider", "admin"}
    clean_role = user_data.role.strip().lower() if user_data.role else "customer"
    if clean_role not in allowed_roles:
        clean_role = "customer"

    new_user = User(
        name=name,
        email=email,
        password_hash=password_hash.hash(user_data.password),
        role=clean_role,
    )

    db.add(new_user)
    db.commit()
    db.refresh(new_user)

    return {
        "message": "Registration successful!",
        "user_id": new_user.id,
        "name": new_user.name,
        "email": new_user.email,
        "role": new_user.role,
    }
#inds the account by email.
#Verifies the submitted password against its stored hash.
#Returns a signed JWT token if the credentials are correct.
#Returns a generic error for incorrect credentials.

@app.post("/api/auth/forgot-password")
@limiter.limit("3/minute")
async def forgot_password(
    request: Request,
    user_data: ForgotPasswordRequest,
    db: Session = Depends(get_db)
):
    email = user_data.email.strip().lower()

    user = db.query(User).filter(User.email == email).first()

    if user is None:
        return {
            "message": "If the account exists, a reset code will be sent."
        }

    # Invalidate previous unused OTPs
    db.query(PasswordResetOTP).filter(
        PasswordResetOTP.user_id == user.id,
        PasswordResetOTP.used == 0
    ).update({"used": 1})

    db.commit()

    otp = generate_reset_otp()

    otp_record = PasswordResetOTP(
        user_id=user.id,
        otp_hash=hash_reset_otp(otp),
        expires_at=datetime.now(timezone.utc) + timedelta(minutes=5),
        used=0
    )

    db.add(otp_record)
    db.commit()

    await send_reset_email(user.email, otp)

    return {
        "message": "If the account exists, a reset code will be sent."
    }

@app.post("/api/auth/request-email-change")
@limiter.limit("3/minute")
async def request_email_change(
    request: Request,
    user_data: EmailChangeRequest,
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db)
):
    current_user = db.query(User).filter(
            User.id == current_user.id
    ).with_for_update().first()

    if current_user is None:
        raise HTTPException(
            status_code=401,
            detail="User not found"
        )

    new_email = user_data.new_email.strip().lower()
    if "@" not in new_email or "." not in new_email.split("@")[-1]:
        raise HTTPException(status_code=400, detail="Invalid email address")

    existing_user = db.query(User).filter(
        User.email == new_email
    ).first()

    if existing_user and existing_user.id != current_user.id:
        raise HTTPException(status_code=409, detail="Email already registered")

    otp = generate_reset_otp()

    old_otps = db.query(EmailChangeOTP).filter(        #1. User enters a new email address.
                                                           #2. Backend checks whether the email is valid and already registered.
                                                              #3. All previous unused email-change OTPs are invalidated.
                                              #4. A new six-digit OTP is generated.#5. Its hash is saved in PostgreSQL #6. The OTP is emailed to the new address #7. User verifies the OTP.                                                            #8. Email is updated after successful verification.

        EmailChangeOTP.user_id == current_user.id,
        EmailChangeOTP.used == 0
    ).with_for_update().all()

    for old_otp in old_otps:
        old_otp.used = 1

    otp_record = EmailChangeOTP(
        user_id=current_user.id,
        new_email=new_email,
        otp_hash=hash_reset_otp(otp),
        expires_at=datetime.now(timezone.utc) + timedelta(minutes=5),
        used=0
    )

    db.add(otp_record)
    db.commit()

    message = MessageSchema(
        subject="EventSphere - Verify Your New Email",
        recipients=[new_email],
        body=f"""
Hello,

Your EventSphere email verification code is:

{otp}

This code is valid for 5 minutes.

If you did not request this change, please ignore this email.

Regards,
EventSphere Team
        """,
        subtype="plain",
    )

    fm = FastMail(email_config)

    try:
        await fm.send_message(message)

    except Exception:
        db.rollback()

        failed_otp = db.query(EmailChangeOTP).filter(
            EmailChangeOTP.id == otp_record.id
        ).first()

        if failed_otp:
            failed_otp.used = 1
            db.commit()

        raise HTTPException(
            status_code=503,
            detail="Unable to send verification email. Please try again."
        )

    return {"message": "Verification code sent if the email address is valid."}
@app.post("/api/auth/verify-email-change")
@limiter.limit("5/minute")
def verify_email_change(
    request: Request,
    user_data: VerifyEmailChangeRequest,
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db)
):
    otp_record = db.query(EmailChangeOTP).filter(
    EmailChangeOTP.user_id == current_user.id,
    EmailChangeOTP.used == 0
).with_for_update().order_by(
    EmailChangeOTP.id.desc()
).first()
    if otp_record is None:
        raise HTTPException(
            status_code=400,
            detail="Invalid or expired verification code"
        )

    stored_expiry = otp_record.expires_at

    if stored_expiry.tzinfo is None:
        stored_expiry = stored_expiry.replace(tzinfo=timezone.utc)

    if stored_expiry <= datetime.now(timezone.utc):
        raise HTTPException(
            status_code=400,
            detail="Verification code expired"
        )

    if otp_record.attempts >= 5:
        raise HTTPException(
            status_code=400,
            detail="Too many incorrect attempts. Request a new OTP."
        )

    if hash_reset_otp(user_data.otp) != otp_record.otp_hash:
        otp_record.attempts += 1

        if otp_record.attempts >= 5:
            otp_record.used = 1

        db.commit()

        raise HTTPException(
            status_code=400,
            detail="Invalid verification code"
        )

    existing_user = db.query(User).filter(
        User.email == otp_record.new_email
    ).first()

    if existing_user and existing_user.id != current_user.id:
        raise HTTPException(
            status_code=409,
            detail="Email already registered"
        )

    current_user.email = otp_record.new_email
    otp_record.used = 1

    db.commit()

    return {
        "message": "Email address updated successfully",
        "email": current_user.email
    }


@app.post("/api/auth/verify-reset-otp")
@limiter.limit("5/minute")
def verify_reset_otp(
    request: Request,
    user_data: VerifyResetOTPRequest,
    db: Session = Depends(get_db)
):
    email = user_data.email.strip().lower()

    user = db.query(User).filter(User.email == email).first()

    if user is None:
        raise HTTPException(
            status_code=400,
            detail="Invalid or expired verification code"
        )

    otp_record = db.query(PasswordResetOTP).filter(
    PasswordResetOTP.user_id == user.id,
    PasswordResetOTP.used == 0
).with_for_update().order_by(
    PasswordResetOTP.id.desc()
).first()

    if otp_record is None:
        raise HTTPException(
            status_code=400,
            detail="Invalid or expired verification code"
        )

    stored_expiry = otp_record.expires_at

    if stored_expiry.tzinfo is None:
        stored_expiry = stored_expiry.replace(tzinfo=timezone.utc)

    if stored_expiry <= datetime.now(timezone.utc):
        raise HTTPException(
            status_code=400,
            detail="Verification code expired"
        )

    if otp_record.attempts >= 5:
        raise HTTPException(
            status_code=400,
            detail="Too many incorrect attempts. Request a new OTP."
        )

    if hash_reset_otp(user_data.otp) != otp_record.otp_hash:
        otp_record.attempts += 1

        if otp_record.attempts >= 5:
            otp_record.used = 1

        db.commit()

        raise HTTPException(
            status_code=400,
            detail="Invalid verification code"
        )

    return {"message": "OTP verified successfully"}


@app.post("/api/auth/reset-password")
@limiter.limit("5/minute")
def reset_password(
    request: Request,
    user_data: ResetPasswordRequest,
    db: Session = Depends(get_db)
):
    email = user_data.email.strip().lower()

    user = db.query(User).filter(User.email == email).first()

    if user is None:
        raise HTTPException(
            status_code=400,
            detail="Invalid or expired verification code"
        )

    otp_record = db.query(PasswordResetOTP).filter(
    PasswordResetOTP.user_id == user.id,
    PasswordResetOTP.used == 0
).with_for_update().order_by(
    PasswordResetOTP.id.desc()
).first()

    if otp_record is None:
        raise HTTPException(
            status_code=400,
            detail="Invalid or expired verification code"
        )

    stored_expiry = otp_record.expires_at

    if stored_expiry.tzinfo is None:
        stored_expiry = stored_expiry.replace(tzinfo=timezone.utc)

    if stored_expiry <= datetime.now(timezone.utc):
        raise HTTPException(
            status_code=400,
            detail="Verification code expired"
        )

    if otp_record.attempts >= 5:
        raise HTTPException(
            status_code=400,
            detail="Too many incorrect attempts. Request a new OTP."
        )

    if hash_reset_otp(user_data.otp) != otp_record.otp_hash:
        otp_record.attempts += 1

        if otp_record.attempts >= 5:
            otp_record.used = 1

        db.commit()

        raise HTTPException(
            status_code=400,
            detail="Invalid verification code"
        )

    if len(user_data.new_password) < 8:
        raise HTTPException(
            status_code=400,
            detail="Password must contain at least 8 characters"
        )

    if (
        not any(c.isupper() for c in user_data.new_password)
        or not any(c.islower() for c in user_data.new_password)
        or not any(c.isdigit() for c in user_data.new_password)
        or not any(not c.isalnum() for c in user_data.new_password)
    ):
        raise HTTPException(
            status_code=400,
            detail="Password must contain uppercase, lowercase, number and special character"
        )

    user.password_hash = password_hash.hash(user_data.new_password)
    user.token_version += 1
    otp_record.used = 1

    db.query(RefreshToken).filter(
        RefreshToken.user_id == user.id
    ).update({"revoked": 1})

    db.commit()

    return {"message": "Password reset successfully"}

@app.post("/api/auth/login")
@limiter.limit("5/minute")   #This limits each IP address to 5 login attempts per minute.
def login_user(
    request: Request,
    user_data: LoginRequest,
    db: Session = Depends(get_db)
):
    email = user_data.email.strip().lower()

    user = db.query(User).filter(User.email == email).first()

    if user is None or not password_hash.verify(
        user_data.password,
        user.password_hash,
    ):
        raise HTTPException(
            status_code=401,
            detail="Invalid email or password"
        )

    # Create access token (30 minutes)
    access_expires = datetime.now(timezone.utc) + timedelta(
        minutes=ACCESS_TOKEN_EXPIRE_MINUTES
    )

    access_token = jwt.encode(
        {
            "sub": str(user.id),
            "exp": access_expires,
            "type": "access",
            "token_version": user.token_version,
        },
        SECRET_KEY,
        algorithm=ALGORITHM,
    )

    # Generate refresh token
    refresh_token, refresh_expires = create_refresh_token(user.id)

    # Store hashed refresh token in PostgreSQL
    stored_token = RefreshToken(
        user_id=user.id,
        token_hash=hash_refresh_token(refresh_token),
        expires_at=refresh_expires,
        revoked=0,
    )

    db.add(stored_token)
    db.commit()

    return {
        "message": "Login successful!",
        "access_token": access_token,
        "refresh_token": refresh_token,
        "token_type": "bearer",
        "user_id": user.id,
        "name": user.name,
        "email": user.email,
        "role": user.role,
    }

class RefreshTokenRequest(BaseModel):
    refresh_token: str 


@app.post("/api/auth/refresh")
def refresh_access_token(
    request: RefreshTokenRequest,
    db: Session = Depends(get_db)
):
    try:
        # Verify refresh token
        payload = jwt.decode(
            request.refresh_token,
            SECRET_KEY,
            algorithms=[ALGORITHM]
        )

        if payload.get("type") != "refresh":
            raise HTTPException(
                status_code=401,
                detail="Invalid refresh token"
            )

        user_id = int(payload.get("sub"))

        # Find the stored token hash
        token_hash = hash_refresh_token(request.refresh_token)

        stored_token = db.query(RefreshToken).filter(
            RefreshToken.token_hash == token_hash,
            RefreshToken.user_id == user_id,
            RefreshToken.revoked == 0
        ).first()

        if stored_token is None:
            raise HTTPException(
                status_code=401,
                detail="Refresh token revoked or not found"
            )

        # Check database expiration
        if stored_token.expires_at <= datetime.now(timezone.utc):
            raise HTTPException(
                status_code=401,
                detail="Refresh token expired"
            )

        user = db.query(User).filter(
            User.id == user_id
        ).first()

        if user is None:
            raise HTTPException(
                status_code=401,
                detail="User not found"
            )

        # Create new access token
        # Create new access token
        access_expires = datetime.now(timezone.utc) + timedelta(
            minutes=ACCESS_TOKEN_EXPIRE_MINUTES
        )

        new_access_token = jwt.encode(
    {
        "sub": str(user.id),
        "exp": access_expires,
        "type": "access",
        "token_version": user.token_version,
    },
    SECRET_KEY,
    algorithm=ALGORITHM,
)

        # Rotate refresh token
        new_refresh_token, new_refresh_expires = create_refresh_token(user.id)

        # Revoke old refresh token
        stored_token.revoked = 1

        # Store new refresh token hash
        new_stored_token = RefreshToken(
            user_id=user.id,
            token_hash=hash_refresh_token(new_refresh_token),
            expires_at=new_refresh_expires,
            revoked=0,
        )

        db.add(new_stored_token)
        db.commit()

        return {
            "access_token": new_access_token,
            "refresh_token": new_refresh_token,
            "token_type": "bearer",
        }

    except (jwt.InvalidTokenError, TypeError, ValueError):
        db.rollback()
        raise HTTPException(
            status_code=401,
            detail="Invalid or expired refresh token"
        )

@app.post("/api/auth/logout")
def logout_user(
    request: RefreshTokenRequest,
    db: Session = Depends(get_db)
):
    token_hash = hash_refresh_token(request.refresh_token)

    stored_token = db.query(RefreshToken).filter(
        RefreshToken.token_hash == token_hash,
        RefreshToken.revoked == 0
    ).first()

    if stored_token is not None:
        stored_token.revoked = 1
        db.commit()

    return {
        "message": "Logout successful!"
    }
class ServiceBookingCreate(BaseModel):
    vendor_id: str
    vendor_name: str
    category_title: str
    package_name: str
    customer_name: str
    customer_phone: str
    event_date: str
    time_slot: str
    guest_count: int = 1
    event_location: str
    special_notes: Optional[str] = ""
    total_amount: int
    payment_method: Optional[str] = "UPI"
    payment_method: Optional[str] = "Cash on delivery"
    amount_paid: Optional[int] = None
    promo_code: Optional[str] = ""  

def push_notification(db: Session, user_id: int, title: str, message: str, category: str = "booking"):
    notif = Notification(
        user_id=user_id,
        title=title,
        message=message,
        category=category,
    )
    db.add(notif)
    db.commit()
@app.get("/api/service-bookings/availability/{vendor_id}")
def check_vendor_availability(
    vendor_id: str,
    event_date: str,
    db: Session = Depends(get_db),
):
    active_bookings = (
        db.query(ServiceBooking)
        .filter(
            ServiceBooking.vendor_id == vendor_id,
            ServiceBooking.event_date == event_date.strip(),
            ServiceBooking.status != "Cancelled",
        )
        .all()
    )

    booked_slots = [b.time_slot for b in active_bookings]
    is_full_day_blocked = (
        "Full Day (24 Hours)" in booked_slots
        or (
            "Morning (9:00 AM - 2:00 PM)" in booked_slots
            and "Evening (6:00 PM - 11:00 PM)" in booked_slots
        )
    )

    return {
        "vendor_id": vendor_id,
        "event_date": event_date.strip(),
        "booked_slots": booked_slots,
        "is_full_day_blocked": is_full_day_blocked,
    }
PROMO_CODES = {
    "WELCOME10": {"type": "percent", "value": 10, "min_amount": 1000, "max_discount": 5000, "label": "10% Off First Booking"},
    "WEDDING20": {"type": "percent", "value": 20, "min_amount": 15000, "max_discount": 15000, "label": "20% Off Wedding & Grand Bundles"},
    "FEST500": {"type": "flat", "value": 500, "min_amount": 2500, "max_discount": 500, "label": "Flat ₹500 Off"},
    "FOOD14": {"type": "flat", "value": 20, "min_amount": 10000, "max_discount": 1000, "label": "Flat 1000 off"}
}
def compute_promo_discount(code: str, base_amount: int) -> tuple[int, str]:
    clean = (code or "").strip().upper()
    if not clean:
        return 0, ""
    promo = PROMO_CODES.get(clean)
    if not promo:
        raise HTTPException(status_code=400, detail=f"Invalid promo code '{clean}'. Try WELCOME10, WEDDING20, or FEST500.")
    if base_amount < promo["min_amount"]:
        raise HTTPException(status_code=400, detail=f"Code '{clean}' requires a minimum order of ₹{promo['min_amount']}.")

    if promo["type"] == "percent":
        disc = min(int(base_amount * promo["value"] / 100), promo["max_discount"])
    else:
        disc = min(promo["value"], base_amount)
    return disc, promo["label"]


class PromoValidateRequest(BaseModel):
    code: str
    amount: int


@app.post("/api/promo/validate")
def validate_promo_code(payload: PromoValidateRequest):
    discount, label = compute_promo_discount(payload.code, payload.amount)
    final_amount = max(0, payload.amount - discount)
    return {
        "valid": True,
        "code": payload.code.strip().upper(),
        "label": label,
        "discount": discount,
        "final_amount": final_amount,
    }
@app.post("/api/service-bookings")
def create_service_booking(
    payload: ServiceBookingCreate,
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db),
):
    if payload.guest_count < 1:
        raise HTTPException(status_code=400, detail="Guest count must be at least 1")
    existing_on_date = (
        db.query(ServiceBooking)
        .filter(
            ServiceBooking.vendor_id == payload.vendor_id,
            ServiceBooking.event_date == payload.event_date.strip(),
            ServiceBooking.status != "Cancelled",
        )
        .all()
    )

    taken_slots = [b.time_slot for b in existing_on_date]
    requested_slot = payload.time_slot.strip()

    if (
        requested_slot in taken_slots
        or "Full Day (24 Hours)" in taken_slots
        or (requested_slot == "Full Day (24 Hours)" and len(taken_slots) > 0)
    ):
        raise HTTPException(
            status_code=409,
            detail=f"Sorry! {payload.vendor_name} is already booked on {payload.event_date} for {requested_slot}. Please choose another slot or date.",
        )
    discount_amt, applied_label = compute_promo_discount(payload.promo_code or "", payload.total_amount)
    final_total = max(0, payload.total_amount - discount_amt)
    new_booking = ServiceBooking(
        user_id=current_user.id,
        vendor_id=payload.vendor_id,
        vendor_name=payload.vendor_name.strip(),
        category_title=payload.category_title.strip(),
        package_name=payload.package_name.strip(),
        customer_name=payload.customer_name.strip(),
        customer_phone=payload.customer_phone.strip(),
        event_date=payload.event_date.strip(),
        time_slot=payload.time_slot.strip(),
        guest_count=payload.guest_count,
        event_location=payload.event_location.strip(),
        special_notes=(payload.special_notes or "").strip(),
        total_amount=final_total,  
        status="Confirmed",
    )
    db.add(new_booking)
    db.commit()
    db.refresh(new_booking)

    paid_now = payload.amount_paid if payload.amount_paid is not None else payload.total_amount
    pay_status = "Advance Paid" if paid_now < payload.total_amount else "Paid"
    txn_ref = f"TXN-{secrets.token_hex(4).upper()}"

    payment = PaymentRecord(
        service_booking_id=new_booking.id,
        payment_method=payload.payment_method or "UPI",
        amount_paid=paid_now,
        payment_status=pay_status,
        transaction_ref=txn_ref,
    )
    db.add(payment)
    db.commit()

    # NEW: Create an automatic notification for the customer
    push_notification(
        db=db,
        user_id=current_user.id,
        title="Booking & Payment Confirmed 🎉",
        message=f"{payload.vendor_name} ({payload.package_name}) booked for {payload.event_date}. {pay_status}: ₹{paid_now} via {payload.payment_method or 'UPI'} (Ref: {txn_ref}).",
        category="payment",
    )

    return {
        "message": "Service booking confirmed!",
        "booking_id": f"ES-SRV-{new_booking.id}",
        "transaction_ref": txn_ref,
        "payment_status": pay_status,
        "amount_paid": paid_now,
        "status": new_booking.status,
    }

@app.get("/api/service-bookings/me")
def get_my_service_bookings(
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db),
):
    records = (
        db.query(ServiceBooking)
        .filter(ServiceBooking.user_id == current_user.id)
        .order_by(ServiceBooking.created_at.desc())
        .all()
    )

    result = []
    for b in records:
        # Look up the matching payment row for this booking
        pay = (
            db.query(PaymentRecord)
            .filter(PaymentRecord.service_booking_id == b.id)
            .first()
        )
        result.append({
            "id": b.id,
            "booking_ref": f"ES-SRV-{b.id}",
            "vendor_name": b.vendor_name,
            "category_title": b.category_title,
            "package_name": b.package_name,
            "customer_name": b.customer_name,
            "customer_phone": b.customer_phone,
            "event_date": b.event_date,
            "time_slot": b.time_slot,
            "guest_count": b.guest_count,
            "event_location": b.event_location,
            "special_notes": b.special_notes,
            "total_amount": b.total_amount,
            "status": b.status,
            # NEW: Payment receipt fields from PaymentRecord
            "payment_status": pay.payment_status if pay else "Paid",
            "amount_paid": pay.amount_paid if pay else b.total_amount,
            "payment_method": pay.payment_method if pay else "UPI",
            "transaction_ref": pay.transaction_ref if pay else "",
        })

    return {"service_bookings": result}
@app.patch("/api/service-bookings/{booking_id}/cancel")
def cancel_service_booking(
    booking_id: int,
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db),
):
    booking = db.query(ServiceBooking).filter(
        ServiceBooking.id == booking_id,
        ServiceBooking.user_id == current_user.id,
    ).first()

    if booking is None:
        raise HTTPException(status_code=404, detail="Service booking not found")

    if booking.status == "Cancelled":
        return {
            "message": "Service booking is already cancelled",
            "booking_id": booking.id,
            "status": booking.status,
        }

    booking.status = "Cancelled"
    db.commit()
    db.refresh(booking)
    push_notification(
        db=db,
        user_id=current_user.id,
        title="Service Booking Cancelled",
        message=f"Your booking ES-SRV-{booking.id} for {booking.vendor_name} on {booking.event_date} has been cancelled.",
        category="cancellation",
    )
    # NEW: Save a cancellation notification
    push_notification(
        db=db,
        user_id=current_user.id,
        title="Service Booking Cancelled",
        message=f"Your booking ES-SRV-{booking.id} for {booking.vendor_name} on {booking.event_date} has been cancelled.",
        category="cancellation",
    )
    return {
        "message": "Service booking cancelled successfully!",
        "booking_id": booking.id,
        "status": booking.status,
    }
class ServiceListingCreate(BaseModel):
    category_title: str
    sub_category: str
    name: str
    location: str
    capacity_or_spec: str
    package_name: str
    price: int
    price_unit: str = "per day"
    description: str


@app.post("/api/provider/services")
def create_provider_service(
    payload: ServiceListingCreate,
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db),
):
    if current_user.role not in ("provider", "admin"):
        raise HTTPException(status_code=403, detail="Only Providers or Admins can publish services.")
    listing = ServiceListing(
        provider_id=current_user.id,
        category_title=payload.category_title.strip(),
        sub_category=payload.sub_category.strip(),
        name=payload.name.strip(),
        location=payload.location.strip(),
        capacity_or_spec=payload.capacity_or_spec.strip(),
        package_name=payload.package_name.strip(),
        price=payload.price,
        price_unit=payload.price_unit.strip(),
        description=payload.description.strip(),
        is_verified=True,
    )
    db.add(listing)
    db.commit()
    db.refresh(listing)
    return {"message": "Service published successfully!", "service_id": listing.id}


@app.get("/api/services")
def get_all_provider_services(db: Session = Depends(get_db)):
    listings = db.query(ServiceListing).order_by(ServiceListing.id.desc()).all()
    return {
        "services": [
            {
                "id": f"custom_{s.id}",
                "category_title": s.category_title,
                "sub_category": s.sub_category,
                "name": s.name,
                "location": s.location,
                "capacity_or_spec": s.capacity_or_spec,
                "package_name": s.package_name,
                "price": s.price,
                "price_unit": s.price_unit,
                "description": s.description,
                "is_verified": s.is_verified,
            }
            for s in listings
        ]
    }
@app.get("/api/provider/bookings")
def get_provider_bookings(
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db),
):
    if current_user.role not in ("provider", "admin"):
        raise HTTPException(status_code=403, detail="Provider or Admin access required.")

    my_listings = (
        db.query(ServiceListing)
        .filter(ServiceListing.provider_id == current_user.id)
        .all()
    )
    my_vendor_ids = {f"custom_{s.id}" for s in my_listings}

    if current_user.role == "admin":
        bookings = db.query(ServiceBooking).order_by(ServiceBooking.id.desc()).all()
    else:
        bookings = (
            db.query(ServiceBooking)
            .filter(ServiceBooking.vendor_id.in_(my_vendor_ids))
            .order_by(ServiceBooking.id.desc())
            .all()
            if my_vendor_ids
            else []
        )

    return {
        "bookings": [
            {
                "id": b.id,
                "booking_ref": f"ES-SRV-{b.id}",
                "vendor_name": b.vendor_name,
                "package_name": b.package_name,
                "customer_name": b.customer_name,
                "customer_phone": b.customer_phone,
                "event_date": b.event_date,
                "time_slot": b.time_slot,
                "guest_count": b.guest_count,
                "event_location": b.event_location,
                "special_notes": b.special_notes,
                "total_amount": b.total_amount,
                "status": b.status,
            }
            for b in bookings
        ]
    }


class BookingStatusUpdate(BaseModel):
    status: str  # "Completed" or "Declined"


@app.patch("/api/provider/bookings/{booking_id}/status")
def update_provider_booking_status(
    booking_id: int,
    payload: BookingStatusUpdate,
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db),
):
    if current_user.role not in ("provider", "admin"):
        raise HTTPException(status_code=403, detail="Provider or Admin access required.")

    new_status = payload.status.strip().capitalize()
    if new_status not in ("Completed", "Declined", "Confirmed"):
        raise HTTPException(status_code=400, detail="Invalid status.")

    booking = db.query(ServiceBooking).filter(ServiceBooking.id == booking_id).first()
    if not booking:
        raise HTTPException(status_code=404, detail="Booking not found.")

    if current_user.role != "admin":
        listing_id = booking.vendor_id.replace("custom_", "")
        owner_listing = (
            db.query(ServiceListing)
            .filter(
                ServiceListing.id == int(listing_id),
                ServiceListing.provider_id == current_user.id,
            )
            .first()
            if listing_id.isdigit()
            else None
        )
        if not owner_listing:
            raise HTTPException(status_code=403, detail="You do not own this service listing.")

    booking.status = new_status
    db.commit()

    push_notification(
        db=db,
        user_id=booking.user_id,
        title=f"Booking {new_status}",
        message=f"Your booking ES-SRV-{booking.id} for {booking.vendor_name} on {booking.event_date} is now {new_status}.",
        category="booking",
    )

    return {"message": f"Booking marked as {new_status}", "status": booking.status}


@app.get("/api/admin/overview")
def get_admin_overview(
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db),
):
    if current_user.role != "admin":
        raise HTTPException(status_code=403, detail="Admin access required.")
    total_users = db.query(User).count()
    total_service_bookings = db.query(ServiceBooking).count()
    total_event_bookings = db.query(Booking).count()
    total_listings = db.query(ServiceListing).count()
    all_bookings = db.query(ServiceBooking).order_by(ServiceBooking.id.desc()).limit(20).all()
    revenue = sum(b.total_amount for b in all_bookings if b.status != "Cancelled")

    return {
        "stats": {
            "total_users": total_users,
            "total_service_bookings": total_service_bookings,
            "total_event_bookings": total_event_bookings,
            "custom_services": total_listings,
            "active_revenue": revenue,
        },
        "recent_bookings": [
            {
                "id": b.id,
                "booking_ref": f"ES-SRV-{b.id}",
                "vendor_name": b.vendor_name,
                "category_title": b.category_title,
                "customer_name": b.customer_name,
                "event_date": b.event_date,
                "total_amount": b.total_amount,
                "status": b.status,
            }
            for b in all_bookings
        ],
    }
@app.get("/api/notifications")
def get_my_notifications(
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db),
):
    items = (
        db.query(Notification)
        .filter(Notification.user_id == current_user.id)
        .order_by(Notification.created_at.desc())
        .limit(50)
        .all()
    )
    unread_count = sum(1 for n in items if not n.is_read)
    return {
        "unread_count": unread_count,
        "notifications": [
            {
                "id": n.id,
                "title": n.title,
                "message": n.message,
                "category": n.category,
                "is_read": n.is_read,
                "created_at": n.created_at.isoformat() if n.created_at else "",
            }
            for n in items
        ],
    }


@app.patch("/api/notifications/read-all")
def mark_all_notifications_read(
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db),
):
    db.query(Notification).filter(
        Notification.user_id == current_user.id,
        Notification.is_read == False,
    ).update({"is_read": True})
    db.commit()
    return {"message": "All notifications marked as read"}
class VerifyPassRequest(BaseModel):
    pass_code: str


@app.post("/api/verify-pass")
def verify_entry_pass(
    payload: VerifyPassRequest,
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db),
):
    code = payload.pass_code.strip().upper()

    # Check if already scanned (prevents duplicate check-ins)
    existing = db.query(PassCheckIn).filter(PassCheckIn.pass_code == code).first()
    if existing:
        raise HTTPException(
            status_code=409,
            detail=f"ALREADY CHECKED IN! Pass {code} ({existing.holder_name}) was already scanned.",
        )

    holder_name = ""
    title = ""

    # Format 1: Service Booking Pass -> PASS-ES-SRV-<id> or ES-SRV-<id>
    if "ES-SRV-" in code:
        try:
            srv_id = int(code.split("ES-SRV-")[-1])
        except ValueError:
            raise HTTPException(status_code=400, detail="Invalid service pass format")

        srv = db.query(ServiceBooking).filter(ServiceBooking.id == srv_id).first()
        if not srv:
            raise HTTPException(status_code=404, detail="Service booking not found")
        if srv.status == "Cancelled":
            raise HTTPException(status_code=400, detail="Cannot check in: Booking is Cancelled")

        holder_name = srv.customer_name
        title = f"{srv.vendor_name} ({srv.event_date})"

    # Format 2: Event Ticket Pass -> PASS-TKT-<id> or TKT-<id>
    elif "TKT-" in code:
        try:
            b_id = int(code.split("TKT-")[-1])
        except ValueError:
            raise HTTPException(status_code=400, detail="Invalid ticket pass format")

        b = db.query(Booking).filter(Booking.id == b_id).first()
        if not b:
            raise HTTPException(status_code=404, detail="Event ticket not found")
        if b.status == "Cancelled":
            raise HTTPException(status_code=400, detail="Cannot check in: Ticket is Cancelled")

        holder_name = b.customer_name
        title = f"{b.event.title} ({b.tickets} Ticket(s))"
    else:
        raise HTTPException(status_code=400, detail="Unrecognized pass code. Use PASS-ES-SRV-<id> or PASS-TKT-<id>")

    checkin = PassCheckIn(
        pass_code=code,
        holder_name=holder_name,
        event_or_service=title,
    )
    db.add(checkin)
    db.commit()

    return {
        "status": "valid",
        "pass_code": code,
        "holder_name": holder_name,
        "title": title,
        "message": "Entry Verified & Checked In!",
    }
class ReviewCreate(BaseModel):
    vendor_id: str
    rating: int = Field(ge=1, le=5)
    comment: str = Field(min_length=2, max_length=500)


@app.get("/api/reviews/{vendor_id}")
def get_vendor_reviews(vendor_id: str, db: Session = Depends(get_db)):
    items = (
        db.query(VendorReview)
        .filter(VendorReview.vendor_id == vendor_id)
        .order_by(VendorReview.created_at.desc())
        .all()
    )
    avg_rating = (
        round(sum(r.rating for r in items) / len(items), 1) if items else None
    )
    return {
        "count": len(items),
        "average_rating": avg_rating,
        "reviews": [
            {
                "id": r.id,
                "user_name": r.user_name,
                "rating": r.rating,
                "comment": r.comment,
                "created_at": r.created_at.strftime("%Y-%m-%d") if r.created_at else "",
            }
            for r in items
        ],
    }

#review
@app.post("/api/reviews")
def create_vendor_review(
    payload: ReviewCreate,
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db),
):
    review = VendorReview(
        vendor_id=payload.vendor_id.strip(),
        user_id=current_user.id,
        user_name=current_user.name,
        rating=payload.rating,
        comment=payload.comment.strip(),
    )
    db.add(review)
    db.commit()
    db.refresh(review)
    return {"message": "Thank you for your review! visit again ", "review_id": review.id}
class GuestCreate(BaseModel):
    booking_ref: str
    guest_name: str
    guest_phone: Optional[str] = ""
    plus_ones: int = 1


class GuestRsvpUpdate(BaseModel):
    rsvp_status: str  # "Attending", "Pending", or "Declined"


@app.get("/api/guests/{booking_ref}")
def get_booking_guests(
    booking_ref: str,
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db),
):
    guests = (
        db.query(EventGuest)
        .filter(
            EventGuest.user_id == current_user.id,
            EventGuest.booking_ref == booking_ref.strip(),
        )
        .order_by(EventGuest.id.desc())
        .all()
    )
    attending_headcount = sum(g.plus_ones for g in guests if g.rsvp_status == "Attending")
    pending_count = sum(1 for g in guests if g.rsvp_status == "Pending")
    declined_count = sum(1 for g in guests if g.rsvp_status == "Declined")

    return {
        "summary": {
            "total_invited_groups": len(guests),
            "attending_headcount": attending_headcount,
            "pending": pending_count,
            "declined": declined_count,
        },
        "guests": [
            {
                "id": g.id,
                "guest_name": g.guest_name,
                "guest_phone": g.guest_phone,
                "plus_ones": g.plus_ones,
                "rsvp_status": g.rsvp_status,
                "invite_code": g.invite_code,
            }
            for g in guests
        ],
    }


@app.post("/api/guests")
def add_booking_guest(
    payload: GuestCreate,
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db),
):
    code = f"RSVP-{secrets.token_hex(3).upper()}"
    guest = EventGuest(
        user_id=current_user.id,
        booking_ref=payload.booking_ref.strip(),
        guest_name=payload.guest_name.strip(),
        guest_phone=(payload.guest_phone or "").strip(),
        plus_ones=max(1, payload.plus_ones),
        rsvp_status="Pending",
        invite_code=code,
    )
    db.add(guest)
    db.commit()
    db.refresh(guest)
    return {"message": "Guest added!", "invite_code": guest.invite_code, "id": guest.id}


@app.patch("/api/guests/{guest_id}/rsvp")
def update_guest_rsvp(
    guest_id: int,
    payload: GuestRsvpUpdate,
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db),
):
    status_clean = payload.rsvp_status.strip().capitalize()
    if status_clean not in ("Attending", "Pending", "Declined"):
        raise HTTPException(status_code=400, detail="Invalid RSVP status.")

    guest = (
        db.query(EventGuest)
        .filter(EventGuest.id == guest_id, EventGuest.user_id == current_user.id)
        .first()
    )
    if not guest:
        raise HTTPException(status_code=404, detail="Guest not found.")

    guest.rsvp_status = status_clean
    db.commit()
    return {"message": f"RSVP updated to {status_clean}"}


@app.delete("/api/guests/{guest_id}")
def delete_booking_guest(
    guest_id: int,
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db),
):
    guest = (
        db.query(EventGuest)
        .filter(EventGuest.id == guest_id, EventGuest.user_id == current_user.id)
        .first()
    )
    if not guest:
        raise HTTPException(status_code=404, detail="Guest not found.")
    db.delete(guest)
    db.commit()
    return {"message": "Guest removed."}
