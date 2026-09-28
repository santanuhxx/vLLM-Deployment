#!/usr/bin/env bash

set -euo pipefail

PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$PROJECT_DIR"

echo "Setting up DeepTrace..."
echo

# Check Python
if ! command -v python3 >/dev/null 2>&1; then
    echo "Error: python3 is not installed."
    exit 1
fi

if ! python3 -c "import sys; sys.exit(0 if sys.version_info >= (3, 11) else 1)"; then
    echo "Error: Python 3.11+ is required."
    python3 --version
    exit 1
fi

python3 --version

# Create/recreate virtual environment
if [ -d "venv" ]; then
    read -r -p "Recreate virtual environment? (y/n) " -n 1 REPLY
    echo

    if [[ "$REPLY" =~ ^[Yy]$ ]]; then
        rm -rf venv
    fi
fi

if [ ! -d "venv" ]; then
    echo "Creating virtual environment..."
    python3 -m venv venv
fi

# Activate environment
source venv/bin/activate

# Upgrade pip
echo "Upgrading pip..."
python -m pip install --upgrade pip

# Install dependencies
if [ -f "requirements-dev.txt" ]; then
    echo "Installing development dependencies..."
    python -m pip install -r requirements-dev.txt
elif [ -f "requirements.txt" ]; then
    echo "Installing dependencies..."
    python -m pip install -r requirements.txt
else
    echo "Warning: No requirements file found; skipping dependency installation."
fi

# Create .env
if [ ! -f ".env" ] && [ -f ".env.example" ]; then
    cp .env.example .env
    echo "Created .env from .env.example."
    echo "Please update .env with your configuration."
fi

echo
echo "DeepTrace setup complete."
echo "Activate the environment with:"
echo
echo "    source venv/bin/activate"