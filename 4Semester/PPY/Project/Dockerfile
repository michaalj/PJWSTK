# Stage 1: dependency resolution
FROM python:3.11-slim AS builder

WORKDIR /app

COPY requirements.txt .

RUN pip install --no-cache-dir --upgrade pip \
 && pip install --no-cache-dir --prefix=/install -r requirements.txt


# Stage 2: runtime image
FROM python:3.11-slim AS runtime

LABEL description="PortfolioSense - Portfolio Risk Analyzer"

RUN groupadd --gid 1001 appgroup \
 && useradd --uid 1001 --gid appgroup --shell /bin/bash --create-home appuser

WORKDIR /app

# Copy installed packages from the builder stage
COPY --from=builder /install /usr/local

# Copy application source
COPY src/ ./src/
COPY pyproject.toml .
COPY README.md .

# Install the package itself so `python -m portfoliosense` works
RUN pip install --no-cache-dir --no-deps -e .

RUN mkdir -p data/cache output \
 && chown -R appuser:appgroup /app

USER appuser

ENTRYPOINT ["python", "-m", "portfoliosense"]
CMD ["--help"]
