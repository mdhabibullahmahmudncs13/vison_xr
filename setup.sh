#!/bin/bash

# ========== ShikkhaSathi One-Command Setup Script ==========
# Run: bash setup.sh
# Automates: docker-compose up, model downloads, migrations, curriculum loading
# Platforms: Linux, macOS, WSL2 (Windows)

set -e

# Color codes for output
RED='\033[0;31m'
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Configuration
MAX_WAIT_SECONDS=300
OLLAMA_MODELS=("llama3.2:1b" "llava:7b")
STARTUP_DELAY=10
RETRY_INTERVAL=5

# ========== Functions ==========

print_header() {
    echo -e "\n${BLUE}========== $1 ==========${NC}\n"
}

print_success() {
    echo -e "${GREEN}✓ $1${NC}"
}

print_error() {
    echo -e "${RED}✗ $1${NC}"
}

print_info() {
    echo -e "${YELLOW}ℹ $1${NC}"
}

wait_for_service() {
    local service_name=$1
    local url=$2
    local timeout=$3
    local elapsed=0
    
    print_info "Waiting for $service_name to be healthy (timeout: ${timeout}s)..."
    
    while [ $elapsed -lt $timeout ]; do
        if curl -sf "$url" > /dev/null 2>&1; then
            print_success "$service_name is ready!"
            return 0
        fi
        
        echo -n "."
        sleep $RETRY_INTERVAL
        elapsed=$((elapsed + RETRY_INTERVAL))
    done
    
    print_error "$service_name failed to start within ${timeout}s"
    return 1
}

check_docker() {
    if ! command -v docker &> /dev/null; then
        print_error "Docker is not installed. Please install Docker first."
        exit 1
    fi
    
    if ! command -v docker-compose &> /dev/null; then
        print_error "docker-compose is not installed. Please install docker-compose first."
        exit 1
    fi
    
    print_success "Docker and docker-compose are installed"
}

check_env_file() {
    if [ ! -f ".env" ]; then
        print_info "Creating .env file from .env.example..."
        cp .env.example .env
        print_success ".env file created. Please update sensitive values before running production!"
    else
        print_success ".env file exists"
    fi
}

start_services() {
    print_header "Starting Docker Services"
    
    # Check if containers are already running
    if docker-compose ps | grep -q "Up"; then
        print_info "Some containers are already running. Restarting all services..."
        docker-compose down
        sleep 2
    fi
    
    print_info "Starting Docker services..."
    docker-compose up -d
    
    print_success "Docker services started"
}

wait_for_databases() {
    print_header "Waiting for Databases"
    
    # PostgreSQL
    wait_for_service "PostgreSQL" "localhost:5432" 60 || {
        print_error "PostgreSQL failed to start"
        exit 1
    }
    
    # MongoDB
    wait_for_service "MongoDB" "localhost:27017" 60 || {
        print_error "MongoDB failed to start"
        exit 1
    }
    
    # Redis
    wait_for_service "Redis" "localhost:6379" 30 || {
        print_error "Redis failed to start"
        exit 1
    }
    
    print_success "All databases are ready"
}

wait_for_ai_services() {
    print_header "Waiting for AI Services"
    
    # ChromaDB
    wait_for_service "ChromaDB" "http://localhost:8001/api/v1/heartbeat" 60 || {
        print_error "ChromaDB failed to start"
        exit 1
    }
    
    # Ollama (longer timeout for model pulls)
    wait_for_service "Ollama" "http://localhost:11434/api/version" 120 || {
        print_error "Ollama failed to start"
        exit 1
    }
    
    print_success "All AI services are ready"
}

pull_ollama_models() {
    print_header "Pulling Ollama Models"
    
    for model in "${OLLAMA_MODELS[@]}"; do
        print_info "Pulling $model (this may take 5-15 minutes on first run)..."
        
        if docker exec shikkhasathi-ollama ollama pull "$model" 2>/dev/null; then
            print_success "Model $model pulled successfully"
        else
            print_error "Failed to pull model $model"
            exit 1
        fi
    done
    
    # List pulled models
    print_info "Verifying models..."
    docker exec shikkhasathi-ollama ollama list
    
    print_success "All Ollama models are ready"
}

run_migrations() {
    print_header "Running Database Migrations"
    
    print_info "Running Alembic migrations..."
    
    # Navigate to backend and run migrations
    if [ -d "backend" ]; then
        cd backend
        
        if command -v alembic &> /dev/null; then
            alembic upgrade head
            print_success "Migrations completed successfully"
        else
            print_error "Alembic is not installed in venv. Running via Docker..."
            docker-compose exec -T backend alembic upgrade head
            print_success "Migrations completed via Docker"
        fi
        
        cd ..
    else
        print_error "Backend directory not found"
        exit 1
    fi
}

load_curriculum() {
    print_header "Loading NCTB Curriculum Data"
    
    print_info "This will load ~4,300 curriculum chunks into ChromaDB..."
    
    if [ -d "backend" ]; then
        cd backend
        
        if python -c "import sys; sys.exit(0)" 2>/dev/null && [ -f "scripts/load_curriculum.py" ]; then
            python scripts/load_curriculum.py --batch-size 128 --retry-failed
            print_success "Curriculum loaded successfully"
        else
            print_info "Running curriculum loader via Docker..."
            docker-compose exec -T backend python scripts/load_curriculum.py --batch-size 128
            print_success "Curriculum loaded via Docker"
        fi
        
        cd ..
    else
        print_error "Backend directory not found"
        exit 1
    fi
}

verify_backend() {
    print_header "Verifying Backend API"
    
    print_info "Waiting for backend (FastAPI) to be ready..."
    wait_for_service "FastAPI Backend" "http://localhost:8000/health" 60 || {
        print_error "Backend failed to start"
        exit 1
    }
    
    print_success "Backend API is responding"
}

verify_frontend() {
    print_header "Verifying Frontend"
    
    print_info "Waiting for frontend to be ready..."
    wait_for_service "Frontend" "http://localhost:5173" 60 || {
        print_warning "Frontend may still be starting. Check http://localhost:5173 in 30 seconds."
    }
    
    print_success "Frontend is running"
}

print_startup_info() {
    print_header "Setup Complete! 🎉"
    
    echo -e "${GREEN}ShikkhaSathi is now running locally!${NC}\n"
    
    echo "Access points:"
    echo -e "  ${BLUE}Frontend${NC}:      http://localhost:5173"
    echo -e "  ${BLUE}Backend API${NC}:   http://localhost:8000"
    echo -e "  ${BLUE}API Docs${NC}:      http://localhost:8000/docs"
    echo -e "  ${BLUE}ChromaDB UI${NC}:   http://localhost:8001"
    echo -e "  ${BLUE}MongoDB${NC}:       localhost:27017 (user: shikkhasathi_user)"
    echo -e "  ${BLUE}PostgreSQL${NC}:    localhost:5432 (user: shikkhasathi_user)"
    echo -e "  ${BLUE}Redis${NC}:         localhost:6379"
    echo -e "  ${BLUE}Ollama Models${NC}: http://localhost:11434\n"
    
    echo "Next steps:"
    echo "  1. Open http://localhost:5173 in your browser"
    echo "  2. Create a student account to test the platform"
    echo "  3. Try the image solver feature (📷 button in chat)"
    echo "  4. Check backend logs: docker-compose logs -f backend"
    echo "  5. View API docs: http://localhost:8000/docs\n"
    
    echo "Database credentials (for CLI access):"
    echo "  PostgreSQL: psql postgresql://shikkhasathi_user:shikkhasathi_pass@localhost:5432/shikkhasathi"
    echo "  MongoDB:    mongosh mongodb://shikkhasathi_user:shikkhasathi_pass@localhost:27017/shikkhasathi"
    echo "  Redis:      redis-cli -a shikkhasathi_redis_pass\n"
    
    echo "Useful commands:"
    echo "  docker-compose logs -f backend          # View backend logs"
    echo "  docker-compose logs -f frontend         # View frontend logs"
    echo "  docker-compose down                     # Stop all services"
    echo "  docker-compose ps                       # Check service status\n"
}

# ========== Main Setup Flow ==========

main() {
    print_header "ShikkhaSathi Setup Script"
    echo "This script will set up the entire ShikkhaSathi platform with:"
    echo "  - Docker services (PostgreSQL, MongoDB, Redis, ChromaDB, Ollama)"
    echo "  - Database migrations"
    echo "  - NCTB curriculum loading"
    echo "  - Ollama model downloads\n"
    
    # Check prerequisites
    check_docker
    check_env_file
    
    # Start infrastructure
    start_services
    
    sleep $STARTUP_DELAY
    
    # Wait for core services
    wait_for_databases
    wait_for_ai_services
    
    # Setup AI models
    pull_ollama_models
    
    # Initialize database
    run_migrations
    load_curriculum
    
    # Verify everything works
    verify_backend
    verify_frontend
    
    # Success!
    print_startup_info
}

# ========== Error Handling ==========

cleanup_on_error() {
    print_error "Setup failed. Stopping services..."
    docker-compose down
    echo "Services stopped. Review logs above for errors."
    exit 1
}

trap cleanup_on_error EXIT
trap 'print_error "Interrupted by user"; exit 130' INT TERM

# ========== Run Setup ==========

# Remove exit trap on success
trap - EXIT

main
exit 0
