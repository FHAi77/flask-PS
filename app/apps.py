# -*- coding:utf-8 -*-
# author:Agam
# datetime:2018-11-05

from flask import Flask, render_template
from flask_login import LoginManager
from flask_mail import Mail
from flask_sqlalchemy import SQLAlchemy

from config import get_config

config = get_config()

app = Flask(__name__)
app.config.from_object(config)

db = SQLAlchemy(app)

login_manager = LoginManager()
login_manager.init_app(app)
login_manager.session_protection = "strong"
login_manager.login_view = "admin.login"

mail = Mail(app)

from app.admin import admin as admin_blueprint
from app.home import home as home_blueprint

app.register_blueprint(admin_blueprint, url_prefix="/admin/")
app.register_blueprint(home_blueprint, url_prefix="/")


@app.errorhandler(404)
def page_not_found(error):
    return render_template("admin/404.html"), 404
