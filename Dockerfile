# Base image with Python
FROM python:3.11-slim

# Install system dependencies (curl + nodejs)
RUN apt-get update && apt-get install -y \
    curl \
    nodejs \
    npm \
    && rm -rf /var/lib/apt/lists/*

# Set working directory
WORKDIR /app

# Copy requirements first (better caching)
COPY requirements.txt .

# Install Python dependencies
RUN pip install --upgrade pip && pip install --no-cache-dir -r requirements.txt

# Copy full project
COPY . .

# Install MCP Node dependencies
WORKDIR /app/tableau-mcp-pinned
RUN npm install && npm run build

# Go back to app root
WORKDIR /app

# Expose FastAPI port
EXPOSE 8000

# Healthcheck (optional but good)
HEALTHCHECK CMD curl --fail http://localhost:8000/ || exit 1

# Run FastAPI app
CMD ["python", "dashboard_app.py"]