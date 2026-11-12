import os
import yaml
from flask import Flask
from my_project.utils.db import db
from my_project.auth.route.booking_route import booking_bp


def create_app():
    app = Flask(__name__)

    config_path = os.path.join(os.path.dirname(os.path.dirname(__file__)), 'config', 'app.yml')
    with open(config_path, 'r', encoding='utf-8') as f:
        config = yaml.safe_load(f)['mysql']

    app.config['SQLALCHEMY_DATABASE_URI'] = (
        f"mysql+pymysql://{config['user']}:{config['password']}@"
        f"{config['host']}:{config['port']}/{config['database']}"
    )
    app.config['SQLALCHEMY_TRACK_MODIFICATIONS'] = False

    db.init_app(app)
    app.register_blueprint(booking_bp)

    return app