# Build and Push Docker Image to Artifact Registry

## Prerequisites
- Docker installed locally on your machine
- gcloud CLI installed and authenticated
- Access to a Google Cloud project

## Step 1: Choose a Project

Available projects:
- `bqts-devtoy-h7vyzg` (Project ID)
- `chloe-sandbox-566p1p` (Project ID)
- `csv-850717890527-20260114` (Project ID)
- `csv-850717890527-20260115` (Project ID)
- `test-test-test-5a8d4` (Project ID)

Replace `YOUR_PROJECT_ID` below with one of these project IDs.

## Step 2: Set Up Artifact Registry (One-time)

```bash
# Set your project
gcloud config set project YOUR_PROJECT_ID

# Create an Artifact Registry repository (if not exists)
gcloud artifacts repositories create docker-repo \
  --repository-format=docker \
  --location=us-central1 \
  --description="Docker repository for data_commons"
```

## Step 3: Configure Docker Authentication

```bash
# Configure Docker to use gcloud as a credential helper
gcloud auth configure-docker us-central1-docker.pkg.dev
```

## Step 4: Build the Docker Image

```bash
# Navigate to the data_commons directory
cd /path/to/data_commons

# Build the image
docker build -t license-finder-app:latest .
```

## Step 5: Tag the Image for Artifact Registry

```bash
# Tag with Artifact Registry URL
docker tag license-finder-app:latest \
  us-central1-docker.pkg.dev/YOUR_PROJECT_ID/docker-repo/license-finder-app:latest

# Optional: Also tag with version
docker tag license-finder-app:latest \
  us-central1-docker.pkg.dev/YOUR_PROJECT_ID/docker-repo/license-finder-app:v1.0.0
```

## Step 6: Push to Artifact Registry

```bash
# Push the image
docker push us-central1-docker.pkg.dev/YOUR_PROJECT_ID/docker-repo/license-finder-app:latest

# Optional: Push version tag
docker push us-central1-docker.pkg.dev/YOUR_PROJECT_ID/docker-repo/license-finder-app:v1.0.0
```

## Step 7: Verify the Image

```bash
# List images in Artifact Registry
gcloud artifacts docker images list us-central1-docker.pkg.dev/YOUR_PROJECT_ID/docker-repo
```

## Step 8: Run the Image (Optional Testing)

```bash
# Pull and run from Artifact Registry
docker run -p 8080:8080 \
  us-central1-docker.pkg.dev/YOUR_PROJECT_ID/docker-repo/license-finder-app:latest
```

The app will be available at `http://localhost:8080`

## All-in-One Script

Run this in your terminal (after replacing YOUR_PROJECT_ID):

```bash
#!/bin/bash
PROJECT_ID="YOUR_PROJECT_ID"
REGION="us-central1"
REPO="docker-repo"
IMAGE="license-finder-app"

# Set project
gcloud config set project $PROJECT_ID

# Create repository
gcloud artifacts repositories create $REPO \
  --repository-format=docker \
  --location=$REGION \
  --description="Docker repository for data_commons" 2>/dev/null || echo "Repository already exists"

# Configure Docker
gcloud auth configure-docker ${REGION}-docker.pkg.dev

# Build image
docker build -t $IMAGE:latest .

# Tag image
docker tag $IMAGE:latest \
  ${REGION}-docker.pkg.dev/${PROJECT_ID}/${REPO}/${IMAGE}:latest

# Push to Artifact Registry
docker push ${REGION}-docker.pkg.dev/${PROJECT_ID}/${REPO}/${IMAGE}:latest

# List images
echo "✓ Image pushed successfully!"
gcloud artifacts docker images list ${REGION}-docker.pkg.dev/${PROJECT_ID}/${REPO}
```

Save this as `build_and_push.sh`, make it executable (`chmod +x build_and_push.sh`), then run it on your local machine with Docker installed.
