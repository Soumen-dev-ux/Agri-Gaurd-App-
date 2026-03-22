# AgriGuard Backend API

This is the backend for the AgriGuard platform, built with Node.js, Express, TypeScript, and Prisma. It processes crop images via the Google Gemini 1.5 Flash Vision model to diagnose diseases and stores the history in a PostgreSQL database.

## Prerequisites

- Node.js (v18 or higher)
- PostgreSQL database
- Google Gemini API Key

## Setup and Run Locally

1. **Install dependencies**:
   \`\`\`bash
   npm install
   \`\`\`

2. **Configure environment variables**:
   Create a \`.env\` file in the root of the backend folder and provide your keys:
   \`\`\`env
   PORT=3000
   DATABASE_URL="postgresql://user:password@localhost:5432/agriguard?schema=public"
   GEMINI_API_KEY="your_api_key_here"
   \`\`\`

3. **Initialize Database** (creates tables):
   \`\`\`bash
   npx prisma db push
   # or
   npx prisma migrate dev
   \`\`\`

4. **Start the server**:
   \`\`\`bash
   # Development
   npm run local
   # Wait, we did not add a run script for dev? Run this:
   npx ts-node-dev src/index.ts
   \`\`\`

## API Documentation

### 1. Health Check
- **Endpoint**: \`GET /health\`
- **Description**: Verifies if the server is running.
- **Response**: \`200 OK\`

### 2. Diagnose Crop Image
- **Endpoint**: \`POST /api/v1/diagnose\`
- **Description**: Accepts a multipart form data image and returns a crop diagnosis.
- **Request Format**: \`multipart/form-data\`
  - \`image\`: (File) The image of the crop (must be .jpg, .jpeg, or .png, max 5MB).
  - \`userId\`: (String, Optional) ID of the user requesting the diagnosis.
- **Response**: \`(JSON)\`
  \`\`\`json
  {
    "success": true,
    "data": {
      "id": "uuid-of-history-record",
      "crop_name": "Tomato",
      "detected_disease": "Late Blight",
      "confidence_score": 0.95,
      "remedy_steps": [
        "Remove and destroy infected leaves.",
        "Apply a copper-based fungicide."
      ]
    }
  }
  \`\`\`
