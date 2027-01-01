"""Flask application entry point for the Kisan backend."""

import os
from pathlib import Path

from dotenv import load_dotenv
from flask import Flask, jsonify

load_dotenv(Path(__file__).resolve().parent.parent / '.env')

from profile_image_cleanup import profile_image_cleanup_bp  # noqa: E402


def create_app():
    app = Flask(__name__)
    app.register_blueprint(profile_image_cleanup_bp)

    @app.get('/health')
    def health():
        return jsonify(success=True, status='ok')

    return app


app = create_app()


if __name__ == '__main__':
    app.run(
        host=os.environ.get('HOST', '0.0.0.0'),
        port=int(os.environ.get('PORT', '5001')),
        debug=os.environ.get('FLASK_DEBUG', '0') == '1',
    )