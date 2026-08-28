# syntax=docker/dockerfile:1

# ---------- Build a small, sane Python web image ----------
FROM python:3.12-slim

# Don't run as root — a container hardening basic.
RUN useradd --create-home appuser

WORKDIR /app

# Copy + install dependencies FIRST: this layer is cached, so source
# changes don't reinstall packages on every build.
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

# Now the application code.
COPY app.py .

USER appuser

EXPOSE 5000

# Let Docker itself report unhealthy containers.
HEALTHCHECK --interval=30s --timeout=3s --start-period=5s --retries=3 \
    CMD python -c "import urllib.request as u; u.urlopen('http://localhost:5000/health')" || exit 1

# gunicorn: production-grade WSGI server (never flask run in prod).
CMD ["gunicorn", "--bind", "0.0.0.0:5000", "--workers", "2", "app:app"]
