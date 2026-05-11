from datetime import datetime
from sqlalchemy import Column, Integer, String, Text, ForeignKey, DateTime
from sqlalchemy.orm import relationship
from database import Base


class User(Base):
    __tablename__ = "users"

    id         = Column(Integer, primary_key=True, index=True, autoincrement=True)
    name       = Column(String(100), nullable=False)
    email      = Column(String(150), unique=True, nullable=False, index=True)
    created_at = Column(DateTime, default=datetime.utcnow, nullable=False)

    # one-to-many: a user can have multiple face encodings (e.g. different angles)
    face_encodings = relationship(
        "FaceEncoding", back_populates="user", cascade="all, delete-orphan"
    )

    def __repr__(self):
        return f"<User id={self.id} name={self.name!r} email={self.email!r}>"


class FaceEncoding(Base):
    __tablename__ = "face_encodings"

    id         = Column(Integer, primary_key=True, index=True, autoincrement=True)
    user_id    = Column(Integer, ForeignKey("users.id", ondelete="CASCADE"), nullable=False, index=True)
    encoding   = Column(Text, nullable=False)   # JSON string of 128 floats
    created_at = Column(DateTime, default=datetime.utcnow, nullable=False)

    user = relationship("User", back_populates="face_encodings")

    def __repr__(self):
        return f"<FaceEncoding id={self.id} user_id={self.user_id}>"
