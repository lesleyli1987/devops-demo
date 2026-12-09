import os

from flask import Flask, jsonify, request

VERSION = os.environ.get("APP_VERSION", "dev-local")

app = Flask(__name__)


@app.get("/")
def index():
    return jsonify({"message": "DevOps demo API", "version": VERSION})


@app.get("/healthz")
def healthz():
    return jsonify({"status": "ok", "version": VERSION}), 200


@app.get("/version")
def version():
    return jsonify({"version": VERSION})


@app.get("/api/add")
def add():
    try:
        a = float(request.args["a"])
        b = float(request.args["b"])
    except (KeyError, ValueError):
        return jsonify({"error": "a and b must be numbers"}), 400

    result = a + b
    if result.is_integer():
        result = int(result)
    return jsonify({"a": a, "b": b, "result": result})


if __name__ == "__main__":
    app.run(host="0.0.0.0", port=8000)

# demo 
