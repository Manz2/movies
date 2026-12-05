import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:movies/core/firebase/firebase_providers.dart';

void main() {
  test('cache size is accepted by cloud_firestore Settings', () {
    // Settings.copyWith (used by the FirebaseFirestore.settings setter)
    // asserts 1 MB..100 MB; a larger value broke every debug start.
    expect(
      () =>
          const Settings(persistenceEnabled: true)
              .copyWith(cacheSizeBytes: firestoreCacheSizeBytes),
      returnsNormally,
    );
  });
}
