#!/bin/bash

# Exit on error
set -e

# Function to check if a command exists
command_exists() {
    command -v "$1" >/dev/null 2>&1
}

echo "Checking dependencies..."

# 1. Ensure curl is installed (Standard on macOS)
if ! command_exists curl; then
    echo "Error: curl not found. Please install it using Homebrew (brew install curl)."
    exit 1
else
    echo "curl is already installed."
fi

# 2. Check/Install arduino-cli
if command_exists arduino-cli; then
    echo "arduino-cli is already installed: $(which arduino-cli)"
else
    echo "arduino-cli not found. Downloading..."
    curl -fsSL https://raw.githubusercontent.com/arduino/arduino-cli/master/install.sh | sh
    if [ -f "./bin/arduino-cli" ]; then
        sudo mv ./bin/arduino-cli /usr/local/bin/
        echo "arduino-cli installed to /usr/local/bin/"
    else
        echo "Error: arduino-cli download failed or binary not found in ./bin/"
        exit 1
    fi
fi

# 3. Configure arduino-cli
echo "Checking arduino-cli configuration..."
set +e
CONFIG_RESULT=$(arduino-cli config init 2>&1)
CONFIG_RET=$?
set -e

if [ $CONFIG_RET -eq 0 ]; then
    echo "arduino-cli configured successfully."
elif echo "$CONFIG_RESULT" | grep -q "already exists"; then
    echo "arduino-cli configuration already exists, skipping."
else
    echo "Error configuring arduino-cli: $CONFIG_RESULT"
    exit 1
fi

# 4. Ensure megaavr core is installed
echo "Checking/Installing Arduino megaavr Boards core..."
arduino-cli core install arduino:megaavr || echo "megaavr core is already installed or installation failed."

# 5. Compile main.ino
echo "Compiling main.ino..."
arduino-cli compile --fqbn arduino:megaavr:nona4809 main/

# 6. Detect and Flash
echo "Detecting Arduino Nano Every port..."
PORT=$(arduino-cli board list | grep -E "Nano|ttyUSB|ttyACM" | awk '{print $1}' | head -n 1)

if [ -z "$PORT" ]; then
  echo "Error: Could not automatically detect Arduino Nano Every. Please connect it and try again."
  exit 1
fi

echo "Found device on $PORT. Uploading..."
arduino-cli upload -p "$PORT" --fqbn arduino:megaavr:nona4809 main/

echo "Done! Successfully compiled and flashed main.ino to Arduino Nano Every."
