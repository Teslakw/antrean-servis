import 'package:antrean_servis/data/remote_id.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('remoteId berformat UUID versi 4', () {
    final id = newRemoteId();

    expect(
      RegExp(
        r'^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$',
      ).hasMatch(id),
      isTrue,
      reason: id,
    );
  });

  test('remoteId tidak berulang', () {
    final ids = {for (var i = 0; i < 1000; i++) newRemoteId()};

    expect(ids, hasLength(1000));
  });
}
