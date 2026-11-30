import 'package:flutter/foundation.dart';

import '../core/queue_code.dart';
import '../data/service_repository.dart';
import '../models/daily_summary.dart';
import '../models/enums.dart';
import '../models/service.dart';
import '../models/status_history.dart';

enum LoadState { idle, loading, ready, error }

/// Sumber data tunggal untuk semua layar.
///
/// Pencarian dan filter dijalankan di memori. Untuk jumlah data di bawah
/// sekitar 2.000 baris ini cukup cepat; kalau melewatinya, pindahkan filter
/// ke query database dan perbarui docs/CONTRACT.md.
class ServiceProvider extends ChangeNotifier {
  ServiceProvider(
    this._repository, {
    Future<void> Function()? resetData,
  }) : _resetData = resetData;

  final ServiceRepository _repository;
  final Future<void> Function()? _resetData;

  LoadState _state = LoadState.idle;
  String? _errorMessage;
  List<Service> _all = const [];
  String _query = '';
  ServiceStatus? _filter;

  LoadState get state => _state;
  String? get errorMessage => _errorMessage;
  String get query => _query;
  ServiceStatus? get filter => _filter;

  /// Servis setelah filter status dan pencarian, urut tanggal masuk terbaru.
  List<Service> get items {
    final keyword = _query.trim().toLowerCase();
    return _all.where((service) {
      final matchStatus = _filter == null || service.status == _filter;
      final matchQuery = keyword.isEmpty ||
          service.customerName.toLowerCase().contains(keyword) ||
          service.queueCode.toLowerCase().contains(keyword);
      return matchStatus && matchQuery;
    }).toList();
  }

  List<Service> get recent => _all.take(5).toList();

  /// Semua servis tanpa filter, dipakai feed notifikasi.
  List<Service> get allServices => List.unmodifiable(_all);

  /// Dipakai layar detail supaya tidak terpengaruh filter daftar.
  Service? findById(int id) {
    for (final service in _all) {
      if (service.id == id) return service;
    }
    return null;
  }

  int countFor(ServiceStatus? status) => status == null
      ? _all.length
      : _all.where((service) => service.status == status).length;

  /// Kode yang akan dipakai penyimpanan berikutnya, untuk tampilan saja.
  String get nextQueueCode {
    final maxSeq = _all.fold<int>(0, (max, service) {
      return service.queueSeq > max ? service.queueSeq : max;
    });
    return formatQueueCode(maxSeq + 1);
  }

  DailySummary summaryFor(DateTime day) {
    bool sameDay(DateTime value) =>
        value.year == day.year &&
        value.month == day.month &&
        value.day == day.day;

    var inCount = 0;
    var doneCount = 0;
    var revenue = 0;
    for (final service in _all) {
      if (sameDay(service.dateIn)) inCount++;
      if (service.dateDone != null && sameDay(service.dateDone!)) doneCount++;
      if (service.dateTaken != null &&
          sameDay(service.dateTaken!) &&
          service.finalCost != null) {
        revenue += service.finalCost!;
      }
    }
    return DailySummary(
      inCount: inCount,
      doneCount: doneCount,
      revenue: revenue,
    );
  }

  Future<void> load() async {
    _state = LoadState.loading;
    _errorMessage = null;
    notifyListeners();
    try {
      _all = await _repository.findAll();
      _state = LoadState.ready;
    } catch (error) {
      _errorMessage = 'Data gagal dimuat. Coba lagi.';
      _state = LoadState.error;
      if (kDebugMode) debugPrint('load() gagal: $error');
    }
    notifyListeners();
  }

  Future<Service> create(ServiceDraft draft) async {
    final created = await _repository.insert(draft);
    // Entri boleh mundur tanggal, jadi daftar diurut ulang seperti findAll.
    _all = [..._all, created]..sort((a, b) {
        final byDate = b.dateIn.compareTo(a.dateIn);
        return byDate != 0 ? byDate : b.id.compareTo(a.id);
      });
    notifyListeners();
    return created;
  }

  Future<void> advanceStatus(int id, {int? finalCost}) async {
    final updated = await _repository.advanceStatus(id, finalCost: finalCost);
    _all = [
      for (final service in _all)
        if (service.id == updated.id) updated else service,
    ];
    notifyListeners();
  }

  Future<List<StatusHistory>> historyFor(int serviceId) =>
      _repository.historyFor(serviceId);

  /// Menghapus penyimpanan lokal lewat callback yang disiapkan `main.dart`.
  /// Provider tidak membuka database sendiri.
  Future<void> resetLocalData() async {
    await _resetData?.call();
    _all = const [];
    _query = '';
    _filter = null;
    _errorMessage = null;
    _state = LoadState.ready;
    notifyListeners();
  }

  void setQuery(String value) {
    if (_query == value) return;
    _query = value;
    notifyListeners();
  }

  void setFilter(ServiceStatus? value) {
    if (_filter == value) return;
    _filter = value;
    notifyListeners();
  }
}
