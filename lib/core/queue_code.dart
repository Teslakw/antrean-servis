/// Format nomor antrean: 1 menjadi SRV-001, 1000 menjadi SRV-1000.
String formatQueueCode(int sequence) {
  final padded = sequence.toString().padLeft(3, '0');
  return 'SRV-$padded';
}
