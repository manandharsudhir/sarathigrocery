import 'package:flutter_test/flutter_test.dart';
import 'package:sarathigrocery/core/data/remote_store.dart';
import 'package:sarathigrocery/core/data/synced_collection.dart';
import 'package:sarathigrocery/core/data/write_queue.dart';

class _Doc {
  _Doc(this.id, this.status, this.note);
  final String id;
  String status;
  String note;
}

void main() {
  test('save() does not send defaults for fields an older document lacks', () async {
    final store = InMemoryRemoteStore();
    // An "old" document written before `note` existed.
    await store.commit([const PutOp('docs', 'd1', {'status': 'placed'})]);

    final docs = SyncedCollection<_Doc>(
      'docs',
      idOf: (d) => d.id,
      toJson: (d) => {'status': d.status, 'note': d.note},
      fromJson: (j) => _Doc(j['id'], j['status'], j['note'] ?? ''),
      merge: (d, j) => d
        ..status = j['status']
        ..note = j['note'] ?? '',
    )..bind(WriteQueue(store));
    await docs.attach();

    final sent = <List<WriteOp>>[];
    store.rejectIf = (ops) {
      sent.add(ops);
      return false;
    };
    docs.items.single.status = 'cancelled';
    docs.save(docs.items.single);
    await pumpEventQueue();
    expect((sent.single.single as PutOp).data, {'status': 'cancelled'});

    sent.clear();
    docs.items.single.note = 'set later';
    docs.save(docs.items.single);
    await pumpEventQueue();
    expect((sent.single.single as PutOp).data, {'note': 'set later'}, reason: 'a real value for a missing field is still sent');
  });
}
