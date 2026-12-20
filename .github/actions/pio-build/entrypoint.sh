#!/bin/bash

readonly CMSIS_VERSION="$1"
readonly CMSIS_ARCHIVE="CMSIS-${CMSIS_VERSION}.tar.bz2"

# Install the development version of ststm32 platform
platformio platform install "https://github.com/platformio/platform-ststm32.git" || {
  exit 1
}

# Install the matching Arduino framework package, then overlay the current
# repository as the framework source so examples build against this workspace.
FRAMEWORK_VERSION="$(python3 -c "import json, os; print(json.load(open(os.path.expanduser('~/.platformio/platforms/ststm32/platform.json')))['packages']['framework-arduinoststm32']['version'])")" || {
  exit 1
}
platformio pkg install --global --package "platformio/framework-arduinoststm32@${FRAMEWORK_VERSION}" || {
  exit 1
}

FRAMEWORK_DIR="$HOME/.platformio/packages/framework-arduinoststm32"
for dir in cores libraries system variants; do
  rm -rf "${FRAMEWORK_DIR:?}/$dir"
  cp -a "$GITHUB_WORKSPACE/$dir" "$FRAMEWORK_DIR/$dir" || {
    exit 1
  }
done
for file in boards.txt platform.txt programmers.txt; do
  cp -f "$GITHUB_WORKSPACE/$file" "$FRAMEWORK_DIR/$file" || {
    exit 1
  }
done

# Download and unpack CMSIS package
wget --no-verbose "https://github.com/stm32duino/ArduinoModule-CMSIS/releases/download/$CMSIS_VERSION/$CMSIS_ARCHIVE" || {
  exit 1
}
tar --extract --bzip2 --file="$CMSIS_ARCHIVE" || {
  exit 1
}
cd "$GITHUB_WORKSPACE/CI/build/" || {
  exit 1
}
python3 platformio-builder.py --board=malyanm300_f070cb --board=nucleo_l152re

exit $?
