# -*- coding:utf-8 -*-
# author:Agam
# datetime:2018-11-05

from flask import render_template

from app.home import home


@home.route("/")
def index():
    return render_template("home/index.html")
