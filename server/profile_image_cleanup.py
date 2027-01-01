"""Trusted Cloudinary cleanup endpoint for superseded profile pictures.

Register this blueprint on the existing Flask backend, for example:

    from profile_image_cleanup import profile_image_cleanup_bp
    app.register_blueprint(profile_image_cleanup_bp)

The endpoint verifies the caller's Firebase ID token, checks that the requested
Cloudinary public ID belongs to that user, and deletes the asset with the
Cloudinary API secret server-side. The secret is never sent to or stored in the
Flutter app.

Required environment/configuration:
  - CLOUDINARY_CLOUD_NAME
  - CLOUDINARY_API_KEY
  - CLOUDINARY_API_SECRET
  - Firebase Admin SDK credentials / application default credentials
    (for example GOOGLE_APPLICATION_CREDENTIALS pointing to a service
    account JSON, or ADC on Google Cloud)
"""

import logging
import os

import cloudinary
import cloudinary.api
import firebase_admin
from firebase_admin import auth as firebase_auth
from flask import Blueprint, jsonify, request

logger = logging.getLogger(__name__)

profile_image_cleanup_bp = Blueprint(
    'profile_image_cleanup',
    __name__,
)

_FOLDER_PREFIX = 'kisan/profile_pictures/profile_'
_REQUIRED_CLOUDINARY_ENV = (
    'CLOUDINARY_CLOUD_NAME',
    'CLOUDINARY_API_KEY',
    'CLOUDINARY_API_SECRET',
)


def _ensure_initialized():
    try:
        firebase_admin.initialize_app()
    except ValueError:
        try:
            firebase_admin.get_app()
        except ValueError:
            raise
    missing = [name for name in _REQUIRED_CLOUDINARY_ENV if not os.environ.get(name)]
    if missing:
        raise RuntimeError(
            'Missing required environment variables: ' + ', '.join(missing)
        )
    cloudinary.config(
        cloud_name=os.environ['CLOUDINARY_CLOUD_NAME'],
        api_key=os.environ['CLOUDINARY_API_KEY'],
        api_secret=os.environ['CLOUDINARY_API_SECRET'],
    )


def _owner_of(public_id):
    if not public_id.startswith(_FOLDER_PREFIX):
        return None
    return public_id[len(_FOLDER_PREFIX):].split('_', 1)[0]


@profile_image_cleanup_bp.route('/api/profile/delete-image', methods=['POST'])
def delete_profile_image():
    try:
        _ensure_initialized()
    except Exception:
        logger.exception('Profile image cleanup backend initialization failed')
        return jsonify(success=False, message='Backend is misconfigured'), 500

    authorization = request.headers.get('Authorization', '')
    if not authorization.startswith('Bearer '):
        return jsonify(success=False, message='Missing authorization'), 401

    id_token = authorization.split(' ', 1)[1]
    try:
        decoded_token = firebase_auth.verify_id_token(id_token)
        uid = decoded_token['uid']
    except Exception:
        return jsonify(success=False, message='Invalid authentication token'), 401

    data = request.get_json(silent=True) or {}
    public_id = data.get('publicId')
    if not isinstance(public_id, str) or not public_id.strip():
        return jsonify(success=False, message='publicId is required'), 400
    public_id = public_id.strip()
    if len(public_id) > 300:
        return jsonify(success=False, message='publicId is invalid'), 400

    if _owner_of(public_id) != uid:
        return jsonify(
            success=False,
            message='Cloudinary asset does not belong to the authenticated user',
        ), 403

    try:
        result = cloudinary.api.delete_resources(
            [public_id],
            resource_type='image',
        )
        deleted = result.get('deleted') or {}
        outcome = deleted.get(public_id)
        if outcome not in ('ok', 'not found'):
            logger.error(
                'Cloudinary delete returned no success for publicId=%s outcome=%s',
                public_id,
                outcome,
            )
            return jsonify(success=False, message='Image deletion failed'), 500
        return jsonify(success=True, deleted=True, result=outcome)
    except Exception as error:
        if 'not found' in str(error).lower():
            return jsonify(success=True, deleted=True, result='not found')
        logger.exception('Cloudinary destroy failed for publicId=%s', public_id)
        return jsonify(success=False, message='Image deletion failed'), 500