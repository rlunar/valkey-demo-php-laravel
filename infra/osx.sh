#!/bin/bash

# Web Development Environment Setup for macOS
set -e

echo "Setting up web development environment..."

# Install Homebrew if not present
if ! command -v brew &> /dev/null; then
    echo "Installing Homebrew..."
    /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
fi

# Install Node.js with nvm
if ! command -v nvm &> /dev/null; then
    echo "Installing nvm..."
    curl -o- https://raw.githubusercontent.com/nvm-sh/nvm/v0.39.0/install.sh | bash
    export NVM_DIR="$HOME/.nvm"
    [ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"
fi

if ! command -v node &> /dev/null; then
    echo "Installing Node.js..."
    nvm install --lts
    nvm use --lts
fi

# Install Python with uv
if ! command -v uv &> /dev/null; then
    echo "Installing uv..."
    curl -LsSf https://astral.sh/uv/install.sh | sh
fi

# Install Docker or Podman
if ! command -v docker &> /dev/null && ! command -v podman &> /dev/null; then
    echo "Installing Podman..."
    brew install podman
    podman machine init
    podman machine start
fi

# Install PHP and extensions for Laravel
echo "Installing PHP and extensions..."
brew install php
brew install php@8.2 || true

# Ensure PHP extensions are available
php -m | grep -q pdo || echo "PDO extension should be included with PHP"
php -m | grep -q redis || pecl install redis

# Install Composer for PHP dependency management
if ! command -v composer &> /dev/null; then
    echo "Installing Composer..."
    curl -sS https://getcomposer.org/installer | php
    sudo mv composer.phar /usr/local/bin/composer
fi

# Start Valkey/Redis container
echo "Starting Valkey container..."
if command -v podman &> /dev/null; then
    podman pull valkey/valkey-bundle:8-alpine
    podman run -d --rm --name valkey-demo -p 16379:6379 valkey/valkey-bundle:8-alpine
elif command -v docker &> /dev/null; then
    docker pull valkey/valkey-bundle:8-alpine
    docker run -d --rm --name valkey-demo -p 16379:6379 valkey/valkey-bundle:8-alpine
fi

echo "Development environment setup complete!"
echo "- Node.js: $(node --version 2>/dev/null || echo 'Not found')"
echo "- Python: $(python3 --version 2>/dev/null || echo 'Not found')"
echo "- PHP: $(php --version 2>/dev/null | head -1 || echo 'Not found')"
echo "- Container runtime: $(podman --version 2>/dev/null || docker --version 2>/dev/null || echo 'Not found')"