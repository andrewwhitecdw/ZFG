#!/bin/bash
set -e

IMAGE_NAME="${IMAGE_NAME:-only-opencode}"
OPENCODE_VERSION="${OPENCODE_VERSION:-v1.2.10}"

cd "$(dirname "$0")"

echo "Building only-opencode container..."
echo "  Image: $IMAGE_NAME"
echo "  OpenCode version: $OPENCODE_VERSION"

docker build \
    --build-arg OPENCODE_VERSION="$OPENCODE_VERSION" \
    -t "$IMAGE_NAME" \
    -f Containerfile \
    .

echo "Build complete: $IMAGE_NAME"
