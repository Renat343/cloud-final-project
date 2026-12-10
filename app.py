from flask import Flask

app = Flask(__name__)


@app.get("/")
def index():
    return {"service": "cloud-demo"}


@app.get("/health")
def health():
    return {"status": "ok"}


@app.get("/version")
def version():
    return {"version": "1.0"}
