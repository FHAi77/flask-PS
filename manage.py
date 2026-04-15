#-*- coding:utf-8 -*-
# author:Agam
# datetime:2018-11-05

import os
from app.apps import app

def main():
    FLASK_ENV = os.getenv('FLASK_ENV', 'development')
    HOST = os.getenv('HOST', '0.0.0.0')
    PORT = int(os.getenv('PORT', 5050))
    
    if FLASK_ENV in ('production', 'container'):
        from waitress import serve
        print(f"Starting production server on {HOST}:{PORT}")
        serve(app, host=HOST, port=PORT)
    else:
        print(f"Starting development server on {HOST}:{PORT}")
        app.run(host=HOST, debug=app.debug, port=PORT)

if __name__ == '__main__':
    main()
