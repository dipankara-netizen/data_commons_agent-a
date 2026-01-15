# Quick Start Guide - Option 2: Build Locally and Push to Artifact Registry

## On Your Local Machine (with Docker installed):

### Step 1: Clone the Repository
```bash
git clone https://github.com/dipankara-netizen/data_commons_agent-a.git
cd data_commons_agent-a
```

### Step 2: Run the Build Script
Choose one of your available projects:
- `bqts-devtoy-h7vyzg`
- `chloe-sandbox-566p1p`
- `csv-850717890527-20260114`
- `csv-850717890527-20260115`
- `test-test-test-5a8d4`

Then run:
```bash
chmod +x build_and_push.sh
./build_and_push.sh bqts-devtoy-h7vyzg
```

Replace `bqts-devtoy-h7vyzg` with your chosen project ID.

### What This Does:
1. ✓ Sets your Google Cloud project
2. ✓ Creates an Artifact Registry repository
3. ✓ Configures Docker authentication
4. ✓ Builds the Docker image
5. ✓ Tags it for Artifact Registry
6. ✓ Pushes it to the registry

### After Successful Push:

**Option A: Deploy to Cloud Run**
```bash
gcloud run deploy license-finder-app \
  --image us-central1-docker.pkg.dev/bqts-devtoy-h7vyzg/docker-repo/license-finder-app:latest \
  --platform managed \
  --region us-central1 \
  --allow-unauthenticated
```

**Option B: Run Locally**
```bash
docker pull us-central1-docker.pkg.dev/bqts-devtoy-h7vyzg/docker-repo/license-finder-app:latest
docker run -p 8080:8080 us-central1-docker.pkg.dev/bqts-devtoy-h7vyzg/docker-repo/license-finder-app:latest
```

Then open: `http://localhost:8080`

## Troubleshooting:

**Docker not found:**
- Install Docker Desktop from https://www.docker.com/products/docker-desktop

**gcloud not found:**
- Install Google Cloud SDK from https://cloud.google.com/sdk/docs/install

**Permission denied error:**
- Run: `gcloud auth application-default login`

**Docker daemon not running:**
- Start Docker Desktop application

---

That's it! Your image will be available in Google Artifact Registry and ready to deploy.
