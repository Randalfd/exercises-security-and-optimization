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

  docker push "$dockerhub_repo:latest"
  echo "Image uploaded successfully"
}

# Main workflow
download_github_repository
build_dockerfile
upload_to_docker_hub

echo "Build and upload completed successfully!"
