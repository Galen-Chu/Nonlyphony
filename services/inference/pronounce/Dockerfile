# pronounce 推論服務：mock（輕量、開發用）與 model（GPU、自架用）兩階段
# model 階段另裝 espeak-ng（GPL）於作業系統層，程式僅以子程序呼叫（ADR-002）
FROM python:3.12-slim AS mock
WORKDIR /srv
ENV PYTHONUNBUFFERED=1 PIP_NO_CACHE_DIR=1
COPY pyproject.toml README.md ./
COPY app ./app
RUN pip install --no-cache-dir .
EXPOSE 8000
CMD ["python", "-m", "uvicorn", "app.main:app", "--host", "0.0.0.0", "--port", "8000"]

FROM mock AS model
RUN apt-get update && apt-get install -y --no-install-recommends espeak-ng \
    && rm -rf /var/lib/apt/lists/*
RUN pip install --no-cache-dir ".[model]"
