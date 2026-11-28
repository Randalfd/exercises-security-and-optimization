#!/bin/bash
set -e

if [ "$#" -ne 2 ]; then
  echo "Usage: ./builder.sh <github-repo> <docker-image>"
  exit 1
fi

# Variables
github_repo="https://github.com/$1"
dockerhub_repo="$2"
repo_name="${1##*/}"

# Variables from docker env
# DOCKER_USER
# DOCKER_PWD

download_github_repository() {
  echo "Downloading repository..."

  if git clone "$github_repo"; then
    cd "$repo_name" || exit 1
    echo "Repository downloaded successfully"
  else
    echo "Failed to download repository"
    exit 1
  fi
}

build_dockerfile() {
  echo "Building Docker image..."

  if [[ -f Dockerfile ]]; then
    docker build -t "$dockerhub_repo:latest" .
    echo "Docker image built successfully"
  else
    echo "No Dockerfile found"
    exit 1
  fi
}
upload_to_docker_hub() {
  echo "Uploading image to Docker Hub..."

  if [[ -z "$DOCKER_USER" || -z "$DOCKER_PWD" ]]; then
    echo "Error: Missing Docker Hub credentials"
    exit 1
  fi

  if ! echo "$DOCKER_PWD" | docker login \
    --username "$DOCKER_USER" \
    --password-stdin; then

    echo "Failed to login to Docker Hub"
    exit 1
  fi

  echo "Login successful"

  if ! docker push "$dockerhub_repo:latest"; then
    echo "Failed to upload image"
    exit 1
  fi

  echo "Image uploaded successfully"
}

# Main workflow
download_github_repository
build_dockerfile
upload_to_docker_hub

echo "Build and upload completed successfully!"
