import os
import sys
import unittest
from unittest.mock import patch

sys.path.insert(0, os.path.dirname(__file__))

os.environ.setdefault('CLOUDINARY_CLOUD_NAME', 'test_cloud')
os.environ.setdefault('CLOUDINARY_API_KEY', 'test_key')
os.environ.setdefault('CLOUDINARY_API_SECRET', 'test_secret')

import app as app_module  # noqa: E402
import profile_image_cleanup  # noqa: E402


class ProfileImageCleanupEndpointTest(unittest.TestCase):
    def setUp(self):
        app_module.app.config.update(TESTING=True)
        self.client = app_module.app.test_client()

    def post(self, public_id, token='valid-token'):
        headers = {'Content-Type': 'application/json'}
        if token is not None:
            headers['Authorization'] = f'Bearer {token}'
        return self.client.post(
            '/api/profile/delete-image',
            json={'publicId': public_id},
            headers=headers,
        )

    @patch('profile_image_cleanup._ensure_initialized')
    @patch('profile_image_cleanup.firebase_auth.verify_id_token')
    @patch('profile_image_cleanup.cloudinary.api.delete_resources')
    def test_deletes_only_the_specified_public_id(
        self, mock_delete, mock_verify, mock_initialize
    ):
        mock_verify.return_value = {'uid': 'user1'}
        public_id = 'kisan/profile_pictures/profile_user1_1700000000000_ab12cd'
        mock_delete.return_value = {'deleted': {public_id: 'ok'}}

        response = self.post(public_id)

        self.assertEqual(response.status_code, 200)
        body = response.get_json()
        self.assertTrue(body['success'])
        self.assertTrue(body['deleted'])
        mock_delete.assert_called_once_with(
            [public_id],
            resource_type='image',
        )

    @patch('profile_image_cleanup._ensure_initialized')
    @patch('profile_image_cleanup.firebase_auth.verify_id_token')
    @patch('profile_image_cleanup.cloudinary.api.delete_resources')
    def test_rejects_public_id_for_another_user(
        self, mock_delete, mock_verify, mock_initialize
    ):
        mock_verify.return_value = {'uid': 'user1'}

        response = self.post(
            'kisan/profile_pictures/profile_user2_1700000000000_ab12cd'
        )

        self.assertEqual(response.status_code, 403)
        mock_delete.assert_not_called()

    @patch('profile_image_cleanup._ensure_initialized')
    @patch('profile_image_cleanup.firebase_auth.verify_id_token')
    def test_missing_token_is_rejected(self, mock_verify, mock_initialize):
        response = self.post(
            'kisan/profile_pictures/profile_user1_1700000000000_ab12cd',
            token=None,
        )

        self.assertEqual(response.status_code, 401)
        mock_verify.assert_not_called()

    @patch('profile_image_cleanup._ensure_initialized')
    @patch('profile_image_cleanup.firebase_auth.verify_id_token')
    def test_invalid_token_is_rejected(self, mock_verify, mock_initialize):
        mock_verify.side_effect = Exception('bad token')

        response = self.post(
            'kisan/profile_pictures/profile_user1_1700000000000_ab12cd'
        )

        self.assertEqual(response.status_code, 401)

    @patch('profile_image_cleanup._ensure_initialized')
    @patch('profile_image_cleanup.firebase_auth.verify_id_token')
    def test_missing_public_id_is_rejected(self, mock_verify, mock_initialize):
        mock_verify.return_value = {'uid': 'user1'}

        response = self.client.post(
            '/api/profile/delete-image',
            json={},
            headers={'Authorization': 'Bearer valid-token'},
        )

        self.assertEqual(response.status_code, 400)

    @patch('profile_image_cleanup._ensure_initialized')
    @patch('profile_image_cleanup.firebase_auth.verify_id_token')
    @patch('profile_image_cleanup.cloudinary.api.delete_resources')
    def test_cloudinary_failure_is_generic(
        self, mock_delete, mock_verify, mock_initialize
    ):
        mock_verify.return_value = {'uid': 'user1'}
        mock_delete.side_effect = Exception('cloudinary secret detail')

        response = self.post(
            'kisan/profile_pictures/profile_user1_1700000000000_ab12cd'
        )

        self.assertEqual(response.status_code, 500)
        self.assertNotIn('cloudinary secret detail', response.get_data(as_text=True))

    @patch('profile_image_cleanup._ensure_initialized')
    @patch('profile_image_cleanup.firebase_auth.verify_id_token')
    @patch('profile_image_cleanup.cloudinary.api.delete_resources')
    def test_missing_asset_is_idempotent(
        self, mock_delete, mock_verify, mock_initialize
    ):
        mock_verify.return_value = {'uid': 'user1'}
        public_id = 'kisan/profile_pictures/profile_user1_1700000000000_ab12cd'
        mock_delete.return_value = {'deleted': {public_id: 'not found'}}

        response = self.post(public_id)

        self.assertEqual(response.status_code, 200)
        self.assertTrue(response.get_json()['deleted'])

    @patch('profile_image_cleanup._ensure_initialized')
    @patch('profile_image_cleanup.firebase_auth.verify_id_token')
    @patch('profile_image_cleanup.cloudinary.api.delete_resources')
    def test_delete_not_found_exception_is_idempotent(
        self, mock_delete, mock_verify, mock_initialize
    ):
        mock_verify.return_value = {'uid': 'user1'}
        mock_delete.side_effect = Exception('Resource not found')

        response = self.post(
            'kisan/profile_pictures/profile_user1_1700000000000_ab12cd'
        )

        self.assertEqual(response.status_code, 200)
        self.assertTrue(response.get_json()['deleted'])

    def test_health_is_registered(self):
        response = self.client.get('/health')

        self.assertEqual(response.status_code, 200)
        self.assertTrue(response.get_json()['success'])


if __name__ == '__main__':
    unittest.main()