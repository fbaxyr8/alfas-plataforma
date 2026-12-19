"""Modelos ORM das tabelas do modelo relacional v1.1 (Anexo A do relatório) usadas pela API.

O esquema da base de dados é criado pelo script database/schema.sql (US_B009). Estas classes só
descrevem as tabelas e colunas de que a API precisa, com os mesmos nomes do dicionário de dados.
"""
from datetime import date, datetime
from typing import Optional

from sqlalchemy import (Boolean, Column, Date, DateTime, Enum, ForeignKey, Integer, SmallInteger, String, Table,
                        Text)
from sqlalchemy.orm import Mapped, mapped_column, relationship

from .database import Base

# A.1 Utilizadores e acessos

role_user = Table(
    "role_user",
    Base.metadata,
    Column("role_id", SmallInteger, ForeignKey("roles.id"), primary_key=True),
    Column("user_id", Integer, ForeignKey("users.id"), primary_key=True),
)


class Gender(Base):
    """Tabela de domínio dos géneros."""

    __tablename__ = "genders"
    id: Mapped[int] = mapped_column(SmallInteger, primary_key=True)
    gender: Mapped[str] = mapped_column(String(50), unique=True)


class SchoolYear(Base):
    """Tabela de domínio dos anos de escolaridade."""

    __tablename__ = "schoolyears"
    id: Mapped[int] = mapped_column(SmallInteger, primary_key=True)
    schoolyear: Mapped[str] = mapped_column(String(50), unique=True)


class UserState(Base):
    """Estados possíveis de uma conta (diagrama de estados, Figura 11)."""

    __tablename__ = "userstates"
    id: Mapped[int] = mapped_column(SmallInteger, primary_key=True)
    state: Mapped[str] = mapped_column(String(50), unique=True)


class Language(Base):
    """Idiomas suportados pela plataforma."""

    __tablename__ = "languages"
    id: Mapped[int] = mapped_column(SmallInteger, primary_key=True)
    code: Mapped[str] = mapped_column(String(50), unique=True)


class Role(Base):
    """Perfis de acesso (user, manager, admin)."""

    __tablename__ = "roles"
    id: Mapped[int] = mapped_column(SmallInteger, primary_key=True)
    name: Mapped[str] = mapped_column(String(30), unique=True)


class User(Base):
    """Utilizadores registados (inclui managers e administradores)."""

    __tablename__ = "users"
    id: Mapped[int] = mapped_column(Integer, primary_key=True)
    name: Mapped[str] = mapped_column(String(120))
    gender_id: Mapped[Optional[int]] = mapped_column(ForeignKey("genders.id"))
    schoolyear_id: Mapped[Optional[int]] = mapped_column(ForeignKey("schoolyears.id"))
    birth_date: Mapped[date] = mapped_column(Date)
    email: Mapped[str] = mapped_column(String(150), unique=True)
    img_url: Mapped[Optional[str]] = mapped_column(String(255))
    email_verified_at: Mapped[Optional[datetime]] = mapped_column(DateTime)
    password: Mapped[str] = mapped_column(String(255))
    remember_token: Mapped[Optional[str]] = mapped_column(String(100))
    userstate_id: Mapped[int] = mapped_column(ForeignKey("userstates.id"))
    language_id: Mapped[int] = mapped_column(ForeignKey("languages.id"))
    deletion_requested_at: Mapped[Optional[datetime]] = mapped_column(DateTime)
    created_at: Mapped[datetime] = mapped_column(DateTime)
    updated_at: Mapped[Optional[datetime]] = mapped_column(DateTime)

    gender: Mapped[Optional[Gender]] = relationship()
    schoolyear: Mapped[Optional[SchoolYear]] = relationship()
    state: Mapped[UserState] = relationship()
    language: Mapped[Language] = relationship()
    roles: Mapped[list[Role]] = relationship(secondary=role_user)
    parental_consent: Mapped[Optional["ParentalConsent"]] = relationship(back_populates="user")


class ParentalConsent(Base):
    """Pedido de consentimento informado do encarregado de educação de um utilizador menor."""

    __tablename__ = "parental_consents"
    id: Mapped[int] = mapped_column(Integer, primary_key=True)
    user_id: Mapped[int] = mapped_column(ForeignKey("users.id"), unique=True)
    guardian_name: Mapped[str] = mapped_column(String(120))
    guardian_email: Mapped[str] = mapped_column(String(150))
    token: Mapped[str] = mapped_column(String(64), unique=True)
    status: Mapped[str] = mapped_column(
        Enum("PENDING", "GRANTED", "REFUSED", "EXPIRED", name="consent_status")
    )
    requested_at: Mapped[datetime] = mapped_column(DateTime)
    expires_at: Mapped[datetime] = mapped_column(DateTime)
    responded_at: Mapped[Optional[datetime]] = mapped_column(DateTime)
    responded_ip: Mapped[Optional[str]] = mapped_column(String(45))

    user: Mapped[User] = relationship(back_populates="parental_consent")


# A.2 Recursos formativos e aprendizagem


class ResourceState(Base):
    """Estados de publicação de conteúdos (DRAFT, PUBLISHED, ARCHIVED)."""

    __tablename__ = "resourcestates"
    id: Mapped[int] = mapped_column(SmallInteger, primary_key=True)
    state: Mapped[str] = mapped_column(String(50), unique=True)


class ResourceType(Base):
    """Tipos de recurso formativo (Workshop, Webinar)."""

    __tablename__ = "resourcetypes"
    id: Mapped[int] = mapped_column(SmallInteger, primary_key=True)
    type: Mapped[str] = mapped_column(String(50), unique=True)


class HealthArea(Base):
    """Áreas de saúde (ex.: nutrição, saúde mental, sono)."""

    __tablename__ = "healthareas"
    id: Mapped[int] = mapped_column(SmallInteger, primary_key=True)
    title: Mapped[str] = mapped_column(String(120))
    subtitle: Mapped[Optional[str]] = mapped_column(String(200))
    description: Mapped[Optional[str]] = mapped_column(Text)
    icon: Mapped[Optional[str]] = mapped_column(String(60))
    img_url: Mapped[Optional[str]] = mapped_column(String(255))
    video_url: Mapped[Optional[str]] = mapped_column(String(255))
    resourcestate_id: Mapped[int] = mapped_column(ForeignKey("resourcestates.id"))

    state: Mapped[ResourceState] = relationship()


class Resource(Base):
    """Recursos formativos (workshops e webinars)."""

    __tablename__ = "resources"
    id: Mapped[int] = mapped_column(Integer, primary_key=True)
    name: Mapped[str] = mapped_column(String(150))
    healtharea_id: Mapped[int] = mapped_column(ForeignKey("healthareas.id"))
    resourcetype_id: Mapped[int] = mapped_column(ForeignKey("resourcetypes.id"))
    resourcestate_id: Mapped[int] = mapped_column(ForeignKey("resourcestates.id"))

    state: Mapped[ResourceState] = relationship()


class ResourceUser(Base):
    """Inscrições dos utilizadores nos recursos."""

    __tablename__ = "resource_user"
    id: Mapped[int] = mapped_column(Integer, primary_key=True)
    user_id: Mapped[int] = mapped_column(ForeignKey("users.id"))
    resource_id: Mapped[int] = mapped_column(ForeignKey("resources.id"))
    favorite: Mapped[bool] = mapped_column(Boolean, default=False)
    enrolled_at: Mapped[datetime] = mapped_column(DateTime)
    completed_at: Mapped[Optional[datetime]] = mapped_column(DateTime)
    reminder_opt_in: Mapped[bool] = mapped_column(Boolean, default=False)


# A.3 Biblioteca virtual e conteúdos


class News(Base):
    """Notícias."""

    __tablename__ = "news"
    id: Mapped[int] = mapped_column(Integer, primary_key=True)
    title: Mapped[str] = mapped_column(String(200))
    description: Mapped[Optional[str]] = mapped_column(Text)
    author: Mapped[Optional[str]] = mapped_column(String(120))
    news_date: Mapped[date] = mapped_column(Date)
    img_url: Mapped[Optional[str]] = mapped_column(String(255))
    healtharea_id: Mapped[Optional[int]] = mapped_column(ForeignKey("healthareas.id"))
    resourcestate_id: Mapped[int] = mapped_column(ForeignKey("resourcestates.id"))

    healtharea: Mapped[Optional[HealthArea]] = relationship()
    state: Mapped[ResourceState] = relationship()


class Activity(Base):
    """Agenda de atividades."""

    __tablename__ = "activities"
    id: Mapped[int] = mapped_column(Integer, primary_key=True)
    title: Mapped[str] = mapped_column(String(200))
    description: Mapped[Optional[str]] = mapped_column(Text)
    activity_datetime: Mapped[datetime] = mapped_column(DateTime)
    url: Mapped[Optional[str]] = mapped_column(String(255))
    healtharea_id: Mapped[Optional[int]] = mapped_column(ForeignKey("healthareas.id"))
    resourcestate_id: Mapped[int] = mapped_column(ForeignKey("resourcestates.id"))

    healtharea: Mapped[Optional[HealthArea]] = relationship()
    state: Mapped[ResourceState] = relationship()
