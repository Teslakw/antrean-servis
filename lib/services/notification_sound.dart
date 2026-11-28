import 'package:flutter/services.dart';

import '../core/notification_feed.dart';
import '../models/service.dart';

/// Memberi bunyi saat ada aktivitas baru selama aplikasi aktif.
///
/// Ini bukan push notification latar belakang. Saat aplikasi pertama kali
/// memuat data, event lama hanya dijadikan baseline supaya tidak berbunyi
/// untuk riwayat yang sudah ada.
class NotificationSoundController {
  NotificationSoundController._();

  static final NotificationSoundController instance =
      NotificationSoundController._();

  final Set<String> _seen = <String>{};
  bool _primed = false;

  void sync(List<Service> services, {required bool isReady}) {
    if (!isReady) {
      return;
    }

    final items = buildServiceNotifications(services, DateTime.now());
    final keys = items.map((item) => item.key).toSet();

    if (!_primed) {
      _seen
        ..clear()
        ..addAll(keys);
      _primed = true;
      return;
    }

    final hasNew = keys.any((key) => !_seen.contains(key));
    _seen
      ..clear()
      ..addAll(keys);

    if (hasNew) {
      SystemSound.play(SystemSoundType.alert);
      HapticFeedback.mediumImpact();
    }
  }
}
