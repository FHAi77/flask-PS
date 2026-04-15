# -*- coding:utf-8 -*-
# author:Agam
# datetime:2018-11-05

import os

from app.apps import app, config

if __name__ == "__main__":
    if config.FLASK_ENV in ("production", "container"):
        import waitress

        host = config.HOST
        port = config.PORT
        threads = int(os.environ.get("WAITRESS_THREADS", 4))
        connection_limit = int(os.environ.get("WAITRESS_CONNECTION_LIMIT", 100))

        print(f"Starting Waitress server on {host}:{port}")
        print(f"Environment: {config.FLASK_ENV}")
        print(f"Threads: {threads}, Connection Limit: {connection_limit}")

        waitress.serve(
            app,
            host=host,
            port=port,
            threads=threads,
            connection_limit=connection_limit,
            url_scheme="http",
        )
    else:
        app.run(
            host=config.HOST,
            port=config.PORT,
            debug=config.DEBUG,
        )
