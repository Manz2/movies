import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';

/// Wendet Batches sofort lokal an, lässt das Commit-Future aber offen – wie die
/// Offline-Queue des SDKs ohne Server-Bestätigung.
class PendingWriteFirestore extends FakeFirebaseFirestore {
  final batches = <PendingBatch>[];

  @override
  WriteBatch batch() {
    final batch = PendingBatch(super.batch());
    batches.add(batch);
    return batch;
  }
}

class PendingBatch implements WriteBatch {
  PendingBatch(this._batch);

  final WriteBatch _batch;
  final server = Completer<void>();
  var writes = 0;

  @override
  void delete(DocumentReference document) {
    writes++;
    _batch.delete(document);
  }

  @override
  Future<void> commit() async {
    unawaited(_batch.commit());
    await server.future;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
