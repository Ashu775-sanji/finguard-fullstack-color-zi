#!/bin/bash
# FinGuard — One-command startup for local development
# Starts backend (port 8000) and frontend (port 5173).

set -e

FRONTEND_PORT="${FRONTEND_PORT:-5173}"
BACKEND_PORT="${BACKEND_PORT:-8000}"

echo "=== FinGuard startup ==="
echo "Backend port:  $BACKEND_PORT"
echo "Frontend port: $FRONTEND_PORT"
echo ""

# --- Backend ---
echo "[1/2] Starting backend on port $BACKEND_PORT ..."
cd "$(dirname "$0")/backend"

if [ -f .venv/bin/activate ]; then
  . .venv/bin/activate
elif [ -f .venv/Scripts/activate ]; then
  . .venv/Scripts/activate
fi

python -m uvicorn app.main:app \
  --host 0.0.0.0 \
  --port "$BACKEND_PORT" \
  --app-dir backend \
  &
BACKEND_PID=$!
echo "   Backend PID: $BACKEND_PID"

# --- Frontend ---
echo ""
echo "[2/2] Starting frontend on port $FRONTEND_PORT ..."
cd "$(dirname "$0")/frontend"

if [ -d node_modules ]; then
  npm run dev -- --port "$FRONTEND_PORT" &
else
  echo "   node_modules not found — running npm install first ..."
  npm install
  npm run dev -- --port "$FRONTEND_PORT" &
fi
FRONTEND_PID=$!
echo "   Frontend PID: $FRONTEND_PID"

echo ""
echo "=== FinGuard is starting up ==="
echo "  Frontend: http://localhost:$FRONTEND_PORT"
echo "  Backend : http://localhost:$BACKEND_PORT/api/v1"
echo "  Health  : http://localhost:$BACKEND_PORT/health"
echo ""
echo "Press Ctrl+C to stop both servers."
echo ""

trap 'echo ""; echo "Shutting down ..."; kill $BACKEND_PID $FRONTEND_PID 2>/dev/null; exit 0' INT

wait
