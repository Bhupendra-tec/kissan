import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart' show defaultTargetPlatform, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return const FirebaseOptions(
          apiKey: 'AIzaSyCt8vu0EGotin14vMyegRE4HX_2EixIGwQ',
          appId: '1:265934566988:android:0b12acc44145de3fe066e9',
          messagingSenderId: '265934566988',
          projectId: 'kissan-ec6bc',
          storageBucket: 'kissan-ec6bc.firebasestorage.app',
        );
      case TargetPlatform.iOS:
        return const FirebaseOptions(
          apiKey: 'AIzaSyCt8vu0EGotin14vMyegRE4HX_2EixIGwQ',
          appId: '1:265934566988:android:0b12acc44145de3fe066e9',
          messagingSenderId: '265934566988',
          projectId: 'kissan-ec6bc',
          storageBucket: 'kissan-ec6bc.firebasestorage.app',
        );
      case TargetPlatform.macOS:
        return const FirebaseOptions(
          apiKey: 'AIzaSyCt8vu0EGotin14vMyegRE4HX_2EixIGwQ',
          appId: '1:265934566988:android:0b12acc44145de3fe066e9',
          messagingSenderId: '265934566988',
          projectId: 'kissan-ec6bc',
          storageBucket: 'kissan-ec6bc.firebasestorage.app',
        );
      case TargetPlatform.windows:
        return const FirebaseOptions(
          apiKey: 'AIzaSyCt8vu0EGotin14vMyegRE4HX_2EixIGwQ',
          appId: '1:265934566988:android:0b12acc44145de3fe066e9',
          messagingSenderId: '265934566988',
          projectId: 'kissan-ec6bc',
          storageBucket: 'kissan-ec6bc.firebasestorage.app',
        );
      case TargetPlatform.linux:
        return const FirebaseOptions(
          apiKey: 'AIzaSyCt8vu0EGotin14vMyegRE4HX_2EixIGwQ',
          appId: '1:265934566988:android:0b12acc44145de3fe066e9',
          messagingSenderId: '265934566988',
          projectId: 'kissan-ec6bc',
          storageBucket: 'kissan-ec6bc.firebasestorage.app',
        );
      case TargetPlatform.fuchsia:
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for fuchsia.',
        );
    }
  }
}