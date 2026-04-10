"""
Pytest configuration and shared fixtures
"""

import pytest
from httpx import AsyncClient

from app.main import app
from app.config import settings


@pytest.fixture
async def async_client():
    """Async HTTP test client"""
    async with AsyncClient(app=app, base_url="http://test") as client:
        yield client


@pytest.fixture
def mock_settings(monkeypatch):
    """Override settings for testing"""
    monkeypatch.setenv("ENVIRONMENT", "test")
    monkeypatch.setenv("DEBUG", "true")
    return settings


# Additional fixtures will be added here:
# - test_db_session: Database session for tests
# - sample_images: Test image files
# - valid_token: Valid JWT token
# - redis_client: Redis connection for cache testing
# etc.
