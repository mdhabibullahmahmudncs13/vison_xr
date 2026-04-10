"""Application configuration"""
from pydantic_settings import BaseSettings
from typing import Optional


class Settings(BaseSettings):
    """Application settings from environment variables"""

    # App
    ENVIRONMENT: str = "development"
    DEBUG: bool = True
    LOG_LEVEL: str = "INFO"

    # Database
    DATABASE_URL: str = "postgresql://shikkhasathi_user:shikkhasathi_pass@postgres:5432/shikkhasathi"
    MONGODB_URI: str = "mongodb://shikkhasathi_user:shikkhasathi_pass@mongo:27017/shikkhasathi"
    REDIS_URL: str = "redis://:shikkhasathi_redis_pass@redis:6379/0"

    # JWT
    SECRET_KEY: str = "your_secure_random_32_char_secret_key_here_12345678"
    JWT_ALGORITHM: str = "HS256"
    JWT_ACCESS_TOKEN_EXPIRY_MINUTES: int = 30
    JWT_REFRESH_TOKEN_EXPIRY_DAYS: int = 7

    # Bcrypt
    BCRYPT_ROUNDS: int = 12

    # CORS
    CORS_ORIGINS: list = ["http://localhost:5173", "http://localhost:3000"]

    # AI Services
    OLLAMA_BASE_URL: str = "http://ollama:11434"
    OLLAMA_LLM_MODEL: str = "llama3.2:1b"
    OLLAMA_VISION_MODEL: str = "llava:7b"
    OLLAMA_TIMEOUT_SECONDS: int = 120

    # ChromaDB
    CHROMADB_URL: str = "http://chromadb:8001"
    CHROMADB_COLLECTION_NAME: str = "nctb_curriculum"

    # Image processing
    MAX_IMAGE_SIZE_MB: int = 10
    IMAGE_UPLOAD_TIMEOUT_SECONDS: int = 120
    IMAGE_TTL_DAYS: int = 30

    # Rate limiting
    IMAGE_SOLVER_RATE_LIMIT: int = 20
    CHAT_RATE_LIMIT: int = 30
    QUIZ_RATE_LIMIT_PER_DAY: int = 100

    class Config:
        env_file = ".env"
        case_sensitive = True


settings = Settings()
