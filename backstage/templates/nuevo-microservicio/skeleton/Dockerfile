FROM python:3.12-slim

WORKDIR /app

COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

COPY main.py .

# Usuario no-root (buena práctica en Kubernetes)
RUN useradd --create-home --uid 10001 appuser
USER 10001

EXPOSE ${{ values.port }}
CMD ["uvicorn", "main:app", "--host", "0.0.0.0", "--port", "${{ values.port }}"]
