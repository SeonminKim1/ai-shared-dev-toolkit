from collections.abc import AsyncIterator, Iterator
from typing import Any
from uuid import uuid4

import pytest
from pymongo import AsyncMongoClient
from pymongo.asynchronous.database import AsyncDatabase
from testcontainers.community.mongodb import MongoDbContainer


# 테스트 실행 전체에서 MongoDB 컨테이너 하나를 함께 쓴다 (Docker 필요).
@pytest.fixture(scope="session")
def mongo_url() -> Iterator[str]:
    with MongoDbContainer("mongo:8") as container:
        yield container.get_connection_url()


# 테스트마다 빈 데이터베이스를 새로 만든다.
@pytest.fixture
async def mongo_db(mongo_url: str) -> AsyncIterator[AsyncDatabase[dict[str, Any]]]:
    client: AsyncMongoClient[dict[str, Any]] = AsyncMongoClient(mongo_url)
    name = f"test_{uuid4().hex}"
    yield client[name]
    await client.drop_database(name)
    await client.close()
