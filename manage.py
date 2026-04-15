# -*- coding: utf-8 -*-
import os

from dotenv import load_dotenv

load_dotenv()

from app.apps import app

if __name__ == "__main__":
    env = os.getenv("FLASK_ENV", "development").lower()
    host = os.getenv("SERVER_HOST", "127.0.0.1")
    port = int(os.getenv("SERVER_PORT", "5050"))

    if env in ["production", "docker"]:
        from waitress import serve

        print(f"Starting Waitress server on http://{host}:{port}")
        serve(app, host=host, port=port)
    else:
        app.run(host=host, debug=True, port=port)
