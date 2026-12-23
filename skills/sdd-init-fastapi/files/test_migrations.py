from alembic import command
from alembic.config import Config
from sqlalchemy import Connection
from sqlalchemy.ext.asyncio import AsyncEngine


# 모델을 고치고 마이그레이션 파일을 빠뜨리면 실패한다.
async def test_migrations_match_models(postgres_engine: AsyncEngine) -> None:
    def check(connection: Connection) -> None:
        config = Config("alembic.ini")
        config.attributes["connection"] = connection
        command.check(config)

    async with postgres_engine.connect() as connection:
        await connection.run_sync(check)
