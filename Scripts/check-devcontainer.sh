#!/usr/bin/env bash
# SPDX-FileCopyrightText: 2026 Sebastien Rousseau
# SPDX-License-Identifier: Apache-2.0 OR MIT
#
# Starts the development container and builds the package in it, with the
# image devcontainer.json names. The container has to be ready within a
# minute once its image is there; the pull depends on the network.
set -euo pipefail
cd "$(dirname "$0")/.."

image="$(python3 -c 'import json; print(json.load(open(".devcontainer/devcontainer.json"))["image"])')"
docker pull --quiet "$image"
start="$(date +%s)"
docker run --rm -v "$PWD:/workspace" -w /workspace "$image" swift --version
elapsed=$(( $(date +%s) - start ))
echo "container ready in ${elapsed}s"
if [ "$elapsed" -ge 60 ]; then
  echo "the development container takes a minute or more to start" >&2
  exit 1
fi
docker run --rm -v "$PWD:/workspace" -w /workspace "$image" swift build --scratch-path /tmp/build
