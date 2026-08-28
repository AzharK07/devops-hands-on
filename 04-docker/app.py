"""Tiny Flask app used to learn Docker & Compose.

A visitor counter backed by Redis, with a /health endpoint for
container HEALTHCHECK and load balancer probes.
"""

import os

import redis
from flask import Flask, jsonify

app = Flask(__name__)

redis_host = os.getenv("REDIS_HOST", "localhost")
redis_port = int(os.getenv("REDIS_PORT", "6379"))
cache = redis.Redis(host=redis_host, port=redis_port, decode_responses=True)


@app.get("/")
def index():
    """Increment and report the visit counter."""
    try:
        count = cache.incr("hits")
    except redis.exceptions.ConnectionError:
        # Fail loudly but with valid JSON — 503 tells the LB "not healthy".
        return jsonify(error="cannot reach redis", redis_host=redis_host), 503
    return jsonify(
        message="Hello from a container!",
        visits=count,
        hostname=os.uname().nodename,          # proves which container replied
    )


@app.get("/health")
def health():
    """Liveness probe target — must be cheap and dependency-free."""
    return jsonify(status="ok"), 200


if __name__ == "__main__":
    # Development server only. In the container we run gunicorn (see Dockerfile).
    app.run(host="0.0.0.0", port=5000)
