import os
from sqlalchemy import URL
from flask import Flask

from app.extensions import db, migrate, mail
from app import models

from app.routes.auth import auth_bp
from app.routes.publica import publica_bp
from app.routes.admin import admin_bp


def create_app():
    app = Flask(__name__)

    app.config["SECRET_KEY"] = os.environ.get(
        "SECRET_KEY",
        "TROQUE-ESTA-CHAVE-EM-DESENVOLVIMENTO"
    )

    app.config["SQLALCHEMY_DATABASE_URI"] = URL.create(
        drivername="postgresql+psycopg",
        username="anavrin",
        password=os.environ.get("POSTGRES_PASSWORD"),
        host="db",
        port=5432,
        database="anavrin"
    )

    app.config["SQLALCHEMY_TRACK_MODIFICATIONS"] = False

    app.config["MAIL_SERVER"] = "smtp.gmail.com"
    app.config["MAIL_PORT"] = 587
    app.config["MAIL_USE_TLS"] = True
    app.config["MAIL_USE_SSL"] = False
    app.config["MAIL_USERNAME"] = os.environ.get("MAIL_USERNAME")
    app.config["MAIL_PASSWORD"] = os.environ.get("MAIL_PASSWORD")
    app.config["MAIL_DEFAULT_SENDER"] = os.environ.get("MAIL_USERNAME")

    app.config["SESSION_COOKIE_HTTPONLY"] = True
    app.config["SESSION_COOKIE_SAMESITE"] = "Lax"

    db.init_app(app)
    migrate.init_app(app, db)
    mail.init_app(app)

    app.register_blueprint(publica_bp)
    app.register_blueprint(auth_bp)
    app.register_blueprint(admin_bp)

    return app