#!/bin/bash
set -e

# ============================================
# Docker Build and Push to Artifact Registry
# ============================================

# Configuration - EDIT THESE VALUES
PROJECT_ID="${1:-YOUR_PROJECT_ID}"
REGION="us-central1"
REPO="docker-repo"
IMAGE="license-finder-app"

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Validate project ID
if [ "$PROJECT_ID" = "YOUR_PROJECT_ID" ]; then
    echo -e "${RED}Error: Please provide a project ID${NC}"
    echo "Usage: ./build_and_push.sh <PROJECT_ID>"
    echo ""
    echo "Available projects:"
    echo "  - bqts-devtoy-h7vyzg"
    echo "  - chloe-sandbox-566p1p"
    echo "  - csv-850717890527-20260114"
    echo "  - csv-850717890527-20260115"
    echo "  - test-test-test-5a8d4"
    exit 1
fi

echo -e "${YELLOW}Starting Docker build and push process...${NC}"
echo "Project ID: $PROJECT_ID"
echo "Region: $REGION"
echo "Repository: $REPO"
echo "Image: $IMAGE"
echo ""

# Step 1: Set project
echo -e "${YELLOW}[1/6] Setting Google Cloud project...${NC}"
gcloud config set project $PROJECT_ID

# Step 2: Create repository
echo -e "${YELLOW}[2/6] Creating Artifact Registry repository...${NC}"
gcloud artifacts repositories create $REPO \
  --repository-format=docker \
  --location=$REGION \
  --description="Docker repository for data_commons" 2>/dev/null || echo "Repository already exists"

# Step 3: Configure Docker
echo -e "${YELLOW}[3/6] Configuring Docker authentication...${NC}"
gcloud auth configure-docker ${REGION}-docker.pkg.dev --quiet

# Step 4: Build image
echo -e "${YELLOW}[4/6] Building Docker image...${NC}"
docker build -t $IMAGE:latest .

# Step 5: Tag image
echo -e "${YELLOW}[5/6] Tagging image for Artifact Registry...${NC}"
docker tag $IMAGE:latest \
  ${REGION}-docker.pkg.dev/${PROJECT_ID}/${REPO}/${IMAGE}:latest
docker tag $IMAGE:latest \
  ${REGION}-docker.pkg.dev/${PROJECT_ID}/${REPO}/${IMAGE}:v1.0.0

# Step 6: Push to Artifact Registry
echo -e "${YELLOW}[6/6] Pushing image to Artifact Registry...${NC}"
docker push ${REGION}-docker.pkg.dev/${PROJECT_ID}/${REPO}/${IMAGE}:latest
docker push ${REGION}-docker.pkg.dev/${PROJECT_ID}/${REPO}/${IMAGE}:v1.0.0

echo ""
echo -e "${GREEN}✓ Image pushed successfully!${NC}"
echo ""
echo "Images in registry:"
gcloud artifacts docker images list ${REGION}-docker.pkg.dev/${PROJECT_ID}/${REPO}

echo ""
echo -e "${GREEN}Next steps:${NC}"
echo "1. Deploy to Cloud Run:"
echo "   gcloud run deploy license-finder-app \\"
echo "     --image ${REGION}-docker.pkg.dev/${PROJECT_ID}/${REPO}/${IMAGE}:latest \\"
echo "     --platform managed \\"
echo "     --region $REGION"
echo ""
echo "2. Or pull and run locally:"
echo "   docker pull ${REGION}-docker.pkg.dev/${PROJECT_ID}/${REPO}/${IMAGE}:latest"
echo "   docker run -p 8080:8080 ${REGION}-docker.pkg.dev/${PROJECT_ID}/${REPO}/${IMAGE}:latest"
