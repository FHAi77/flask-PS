#-*- coding:utf-8 -*-
# author:Agam
# datetime:2018-11-05

import os
from flask import Flask, render_template
from flask_sqlalchemy import SQLAlchemy
from flask_login import LoginManager
from flask_mail import Mail
from dotenv import load_dotenv

load_dotenv()

app = Flask(__name__)

FLASK_ENV = os.getenv('FLASK_ENV', 'development')

DB_HOST = os.getenv('DB_HOST', '127.0.0.1')
DB_PORT = os.getenv('DB_PORT', '3306')
DB_NAME = os.getenv('DB_NAME', 'dbname')
DB_USER = os.getenv('DB_USER', 'user')
DB_PASSWORD = os.getenv('DB_PASSWORD', 'password')
DB_CHARSET = os.getenv('DB_CHARSET', 'utf8mb4')

DATABASE_URI = os.getenv('DATABASE_URI')
if DATABASE_URI:
    app.config["SQLALCHEMY_DATABASE_URI"] = DATABASE_URI
else:
    app.config["SQLALCHEMY_DATABASE_URI"] = f"mysql+pymysql://{DB_USER}:{DB_PASSWORD}@{DB_HOST}:{DB_PORT}/{DB_NAME}?charset={DB_CHARSET}"

app.config["SQLALCHEMY_TRACK_MODIFICATIONS"] = False
app.config['SECRET_KEY'] = os.getenv('SECRET_KEY', 'd890fbe7e26c4c3eb557b6009e3f4d3d')

if FLASK_ENV == 'production':
    app.debug = False
elif FLASK_ENV == 'testing':
    app.debug = False
    app.config['TESTING'] = True
else:
    app.debug = os.getenv('FLASK_DEBUG', 'True').lower() == 'true'

db = SQLAlchemy(app)

app.config['MAIL_SERVER'] = os.getenv('MAIL_SERVER', 'smtp.163.com')
app.config['MAIL_PORT'] = int(os.getenv('MAIL_PORT', 465))
app.config['MAIL_USE_SSL'] = os.getenv('MAIL_USE_SSL', 'True').lower() == 'true'
app.config['MAIL_USE_TLS'] = os.getenv('MAIL_USE_TLS', 'False').lower() == 'true'
app.config['MAIL_USERNAME'] = os.getenv('MAIL_USERNAME', '')
app.config['MAIL_PASSWORD'] = os.getenv('MAIL_PASSWORD', '')
app.config['MAIL_DEFAULT_SENDER'] = os.getenv('MAIL_DEFAULT_SENDER', '')

mail = Mail(app)

from app.admin import admin as admin_blueprint
from app.home import home as home_blueprint
app.register_blueprint(admin_blueprint, url_prefix='/admin/')
app.register_blueprint(home_blueprint, url_prefix='/')

@app.errorhandler(404)
def page_not_found(error):
    return render_template("admin/404.html"), 404
