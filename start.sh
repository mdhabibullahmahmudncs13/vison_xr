#!/bin/bash

# ShikkhaSathi Quick Start Script
# Starts frontend dev server and shows access information

set -e

echo ""
echo "🚀 ShikkhaSathi - Starting Frontend Dev Server"
echo "=================================================="
echo ""

# Change to frontend directory
cd "$(dirname "$0")/frontend"

# Check if node_modules exists, if not install
if [ ! -d "node_modules" ]; then
    echo "📦 Installing dependencies (first time only)..."
    npm install
fi

# Start Vite dev server
echo ""
echo "✅ Starting Vite dev server..."
echo ""
echo "═══════════════════════════════════════════════"
echo "🌐 Frontend Development Server"
echo "═══════════════════════════════════════════════"
echo ""
echo "📱 Local:   http://localhost:5173"
echo "🌐 Network: Use your local IP address:5173"
echo ""
echo "📖 View pages at:"
echo "   Student:  http://localhost:5173/student/dashboard"
echo "   Teacher:  http://localhost:5173/teacher/dashboard"
echo "   Parent:   http://localhost:5173/parent/dashboard"
echo ""
echo "🔗 API Backend:"
echo "   Endpoint: http://localhost:8000"
echo "   Docs:     http://localhost:8000/docs"
echo ""
echo "📊 Database:"
echo "   MongoDB:  mongodb://localhost:27017"
echo "   PostgreSQL: postgresql://localhost:5432"
echo "   Redis:    redis://localhost:6379"
echo ""
echo "🤖 AI Services:"
echo "   Ollama:   http://localhost:11434"
echo "   ChromaDB: http://localhost:8001"
echo ""
echo "═══════════════════════════════════════════════"
echo ""
echo "Press Ctrl+C to stop the dev server"
echo ""
echo "═══════════════════════════════════════════════"
echo ""

# Start the dev server
npm run dev
