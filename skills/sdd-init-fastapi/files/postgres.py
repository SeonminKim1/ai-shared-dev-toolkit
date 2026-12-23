import os

from sqlalchemy import MetaData
from sqlalchemy.ext.asyncio import AsyncEngine, create_async_engine
from sqlalchemy.orm import DeclarativeBase


# 모든 PostgreSQL 테이블 모델의 부모. 제약 이름을 고정해 마이그레이션에서 고치고 지울 수 있게 한다.
class Base(DeclarativeBase):
    metadata = MetaData(
        naming_convention={
            "ix": "ix_%(table_name)s_%(column_0_N_name)s",
            "uq": "uq_%(table_name)s_%(column_0_N_name)s",
            "ck": "ck_%(table_name)s_%(constraint_name)s",
            "fk": "fk_%(table_name)s_%(column_0_N_name)s_%(referred_table_name)s",
            "pk": "pk_%(table_name)s",
        }
    )


# 접속 주소는 DATABASE_URL 환경 변수에서 읽는다.
def get_database_url() -> str:
    return os.getenv(
        "DATABASE_URL", "postgresql+asyncpg://postgres:postgres@localhost:5432/postgres"
    )


# 앱이 시작할 때 한 번 만들고, 끝날 때 dispose한다.
def create_engine() -> AsyncEngine:
    return create_async_engine(get_database_url(), pool_pre_ping=True)
