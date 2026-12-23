import asyncio
import importlib
import pkgutil
from logging.config import fileConfig

from alembic import context
from sqlalchemy import Connection
from sqlalchemy.ext.asyncio import create_async_engine

import src.models
from src.core.db.postgres import Base, get_database_url

# src/models의 모듈을 모두 불러와 새 테이블이 자동 생성에서 빠지지 않게 한다.
for module in pkgutil.walk_packages(src.models.__path__, prefix="src.models."):
    importlib.import_module(module.name)


# 받은 연결로 마이그레이션을 실행한다.
def run_migrations(connection: Connection) -> None:
    context.configure(
        connection=connection,
        target_metadata=Base.metadata,
        compare_server_default=True,
    )
    with context.begin_transaction():
        context.run_migrations()


# alembic 명령으로 실행하면 DATABASE_URL의 DB에 붙는다.
async def run_with_database_url() -> None:
    engine = create_async_engine(get_database_url())
    async with engine.connect() as connection:
        await connection.run_sync(run_migrations)
    await engine.dispose()


if context.is_offline_mode():
    context.configure(
        url=get_database_url(), target_metadata=Base.metadata, literal_binds=True
    )
    with context.begin_transaction():
        context.run_migrations()
elif (test_connection := context.config.attributes.get("connection")) is not None:
    # 테스트는 자기 연결을 넘긴다. 이때는 DATABASE_URL에 붙지 않는다.
    run_migrations(test_connection)
else:
    if context.config.config_file_name is not None:
        fileConfig(context.config.config_file_name)
    asyncio.run(run_with_database_url())
