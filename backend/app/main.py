"""
ShikkhaSathi FastAPI Application
Main entry point for the backend API
"""

from fastapi import FastAPI, Request
from fastapi.middleware.cors import CORSMiddleware
from fastapi.responses import JSONResponse
import logging

from app.config import settings

# Configure logging
logging.basicConfig(level=settings.LOG_LEVEL)
logger = logging.getLogger(__name__)

# Create FastAPI app
app = FastAPI(
    title="ShikkhaSathi API",
    description="AI-powered adaptive learning platform for Bangladeshi students (grades 6–12)",
    version="0.1.0",
    docs_url="/docs",
    redoc_url="/redoc",
    openapi_url="/openapi.json",
)

# CORS middleware
app.add_middleware(
    CORSMiddleware,
    allow_origins=settings.CORS_ORIGINS,
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)


# ========== Health Check Endpoint ==========
@app.get("/health", tags=["Health"])
async def health_check():
    """
    Health check endpoint for Docker/Kubernetes
    Returns: {"status": "healthy", "version": "0.1.0"}
    """
    return {
        "status": "healthy",
        "version": "0.1.0",
        "environment": settings.ENVIRONMENT,
    }


# ========== Root Endpoint ==========
@app.get("/", tags=["Root"])
async def root():
    """
    Root endpoint
    Returns: Welcome message with API documentation links
    """
    return {
        "name": "ShikkhaSathi",
        "description": "স্টাডি কম্প্যানিয়ন - AI-powered adaptive learning platform",
        "version": "0.1.0",
        "docs": "/docs",
        "redoc": "/redoc",
    }


# ========== API Routes (To Be Implemented) ==========
# Import routes here as they are implemented
# from app.routes import auth, chat, quiz, image_solver, gamification, etc.


# ========== Error Handlers ==========
@app.exception_handler(Exception)
async def global_exception_handler(request: Request, exc: Exception):
    """Global exception handler"""
    logger.error(f"Unhandled exception: {exc}", exc_info=True)
    return JSONResponse(
        status_code=500,
        content={"detail": "Internal server error", "request_path": str(request.url)},
    )


# ========== Startup/Shutdown Events ==========
@app.on_event("startup")
async def startup_event():
    """Application startup event"""
    logger.info(f"🚀 ShikkhaSathi API starting... (Environment: {settings.ENVIRONMENT})")
    # TODO: Initialize database connections, load models, etc.


@app.on_event("shutdown")
async def shutdown_event():
    """Application shutdown event"""
    logger.info("✋ ShikkhaSathi API shutting down...")
    # TODO: Cleanup connections, close resources, etc.


if __name__ == "__main__":
    import uvicorn

    uvicorn.run(
        "app.main:app",
        host="0.0.0.0",
        port=8000,
        reload=settings.DEBUG,
        log_level=settings.LOG_LEVEL.lower(),
    )
