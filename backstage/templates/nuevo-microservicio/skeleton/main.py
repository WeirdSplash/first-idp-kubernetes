from fastapi import FastAPI

app = FastAPI(
    title="${{ values.name }}",
    description="${{ values.description }}",
    version="0.1.0",
)


@app.get("/health")
def health() -> dict:
    """Usado por las probes de liveness y readiness en Kubernetes."""
    return {"status": "ok", "service": "${{ values.name }}"}


@app.get("/")
def root() -> dict:
    return {"message": "Hola desde ${{ values.name }}"}
