# Production Dockerfile for Render (Zero-Defect Deployment)
FROM python:3.11-slim

ENV PYTHONUNBUFFERED=1 \
    PORT=10000

# Install Tesseract OCR & required system libraries
RUN apt-get update && apt-get install -y --no-install-recommends \
    tesseract-ocr \
    tesseract-ocr-eng \
    tesseract-ocr-osd \
    libgl1 \
    libglib2.0-0 \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /app

# Install Python requirements
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

# Copy application files
COPY . .

# Ensure all runtime folders exist
RUN mkdir -p uploads generated_reports static/annotated static/samples database tessdata

# Expose Render standard port
EXPOSE 10000

# Guaranteed dynamic port binding for Render
CMD ["sh", "-c", "gunicorn --bind 0.0.0.0:${PORT:-10000} --workers 2 --threads 4 --timeout 120 --access-logfile - --error-logfile - app:app"]

