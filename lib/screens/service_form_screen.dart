import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../core/app_theme.dart';
import '../core/formatters.dart';
import '../core/validators.dart';
import '../models/enums.dart';
import '../models/service.dart';
import '../providers/service_provider.dart';
import '../services/photo_storage.dart';
import 'service_detail_screen.dart';

class ServiceFormScreen extends StatefulWidget {
  const ServiceFormScreen({this.photoStorage, super.key});

  final PhotoStorage? photoStorage;

  @override
  State<ServiceFormScreen> createState() => _ServiceFormScreenState();
}

class _ServiceFormScreenState extends State<ServiceFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _brandController = TextEditingController();
  final _complaintController = TextEditingController();
  final _costController = TextEditingController();
  final _dateController = TextEditingController();

  DeviceType _deviceType = DeviceType.laptop;
  DateTime _dateIn = DateUtils.dateOnly(DateTime.now());
  AutovalidateMode _autovalidate = AutovalidateMode.disabled;
  bool _saving = false;
  bool _dirty = false;
  bool _saved = false;
  String? _photoPath;
  late final PhotoStorage _photoStorage;

  @override
  void initState() {
    super.initState();
    _photoStorage = widget.photoStorage ?? PhotoStorage();
    _dateController.text = formatTanggal(_dateIn);
    for (final controller in [
      _nameController,
      _phoneController,
      _brandController,
      _complaintController,
      _costController,
    ]) {
      controller.addListener(_markDirty);
    }
  }

  @override
  void dispose() {
    if (!_saved && _photoPath != null) {
      unawaited(_photoStorage.delete(_photoPath));
    }
    for (final controller in [
      _nameController,
      _phoneController,
      _brandController,
      _complaintController,
      _costController,
    ]) {
      controller
        ..removeListener(_markDirty)
        ..dispose();
    }
    _dateController.dispose();
    super.dispose();
  }

  void _markDirty() {
    if (_dirty) return;
    setState(() => _dirty = true);
  }

  void _setDeviceType(DeviceType value) {
    if (_deviceType == value) return;
    setState(() {
      _deviceType = value;
      _dirty = true;
    });
  }

  Future<void> _pickDate() async {
    final today = DateUtils.dateOnly(DateTime.now());
    final initial = _dateIn.isAfter(today) ? today : _dateIn;
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2000),
      lastDate: today,
      helpText: 'Pilih tanggal masuk',
      cancelText: 'Batal',
      confirmText: 'Pilih',
      builder: (dialogContext, child) {
        return Localizations(
          locale: const Locale('id', 'ID'),
          delegates: GlobalMaterialLocalizations.delegates,
          child: child!,
        );
      },
    );
    if (picked == null || !mounted) return;
    final date = DateUtils.dateOnly(picked);
    if (DateUtils.isSameDay(date, _dateIn)) return;
    setState(() {
      _dateIn = date;
      _dateController.text = formatTanggal(date);
      _dirty = true;
    });
  }

  Future<void> _pickPhoto(ImageSource source) async {
    final result = await _photoStorage.pick(source);
    if (!mounted) return;

    switch (result.status) {
      case PhotoPickStatus.picked:
        final previous = _photoPath;
        setState(() {
          _photoPath = result.path;
          _dirty = true;
        });
        if (previous != null && previous != result.path) {
          unawaited(_photoStorage.delete(previous));
        }
        return;
      case PhotoPickStatus.cancelled:
        return;
      case PhotoPickStatus.denied:
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              source == ImageSource.camera
                  ? 'Izin kamera ditolak. Pilih dari galeri atau izinkan kamera di Pengaturan.'
                  : 'Izin galeri ditolak. Coba lagi.',
            ),
          ),
        );
        return;
      case PhotoPickStatus.failed:
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Foto gagal dipilih. Coba lagi.')),
        );
        return;
    }
  }

  Future<void> _removePhoto() async {
    final path = _photoPath;
    if (path == null) return;
    setState(() {
      _photoPath = null;
      _dirty = true;
    });
    await _photoStorage.delete(path);
  }

  Future<void> _confirmDiscard() async {
    final discard = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Buang perubahan?'),
          content: const Text('Isian form akan hilang.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Lanjut mengisi'),
            ),
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('Buang'),
            ),
          ],
        );
      },
    );
    if (discard != true || !mounted) return;
    Navigator.of(context).pop();
  }

  Future<void> _save() async {
    if (_saving) return;
    final form = _formKey.currentState;
    if (form == null) return;
    if (!form.validate()) {
      setState(() => _autovalidate = AutovalidateMode.onUserInteraction);
      return;
    }

    FocusScope.of(context).unfocus();
    setState(() => _saving = true);

    final provider = context.read<ServiceProvider>();
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);

    final draft = ServiceDraft(
      customerName: _nameController.text.trim(),
      phone: _phoneController.text.trim(),
      deviceType: _deviceType,
      brand: _brandController.text.trim(),
      complaint: _complaintController.text.trim(),
      estimatedCost: parseRupiah(_costController.text),
      photoPath: _photoPath,
      dateIn: _dateIn,
    );

    try {
      final service = await provider.create(draft);
      _saved = true;
      if (!mounted) return;
      unawaited(
        navigator.pushReplacement<void, void>(
          MaterialPageRoute<void>(
            builder: (_) => ServiceDetailScreen(serviceId: service.id),
          ),
        ),
      );
      messenger.showSnackBar(
        SnackBar(content: Text('Servis ${service.queueCode} tersimpan.')),
      );
    } catch (error) {
      if (!mounted) return;
      setState(() => _saving = false);
      messenger.showSnackBar(
        const SnackBar(content: Text('Servis gagal disimpan. Coba lagi.')),
      );
      if (kDebugMode) {
        debugPrint('create() gagal: $error');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_dirty && !_saving,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop || _saving) return;
        unawaited(_confirmDiscard());
      },
      child: Scaffold(
        appBar: AppBar(title: const Text('Servis baru')),
        body: SafeArea(
          top: false,
          child: Column(
            children: [
              Expanded(
                child: Form(
                  key: _formKey,
                  autovalidateMode: _autovalidate,
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const _SectionLabel('Pelanggan'),
                        const SizedBox(height: 10),
                        TextFormField(
                          key: const ValueKey('field-nama'),
                          controller: _nameController,
                          textInputAction: TextInputAction.next,
                          textCapitalization: TextCapitalization.words,
                          decoration: const InputDecoration(
                            labelText: 'Nama pelanggan',
                            hintText: 'Budi Santoso',
                          ),
                          validator: validateCustomerName,
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          key: const ValueKey('field-phone'),
                          controller: _phoneController,
                          keyboardType: TextInputType.phone,
                          textInputAction: TextInputAction.next,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                            LengthLimitingTextInputFormatter(13),
                          ],
                          decoration: const InputDecoration(
                            labelText: 'Nomor HP',
                            hintText: '08xxxxxxxxxx',
                          ),
                          validator: validatePhone,
                        ),
                        const SizedBox(height: 20),
                        const _SectionLabel('Perangkat'),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            Expanded(
                              child: _DeviceChip(
                                key: const ValueKey('device-laptop'),
                                label: 'Laptop',
                                icon: Icons.laptop_mac_rounded,
                                selected: _deviceType == DeviceType.laptop,
                                onTap: () => _setDeviceType(DeviceType.laptop),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: _DeviceChip(
                                key: const ValueKey('device-hp'),
                                label: 'HP',
                                icon: Icons.smartphone_rounded,
                                selected: _deviceType == DeviceType.hp,
                                onTap: () => _setDeviceType(DeviceType.hp),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          key: const ValueKey('field-brand'),
                          controller: _brandController,
                          textInputAction: TextInputAction.next,
                          textCapitalization: TextCapitalization.words,
                          decoration: const InputDecoration(
                            labelText: 'Merek perangkat',
                            hintText: 'Lenovo',
                          ),
                          validator: validateBrand,
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          key: const ValueKey('field-complaint'),
                          controller: _complaintController,
                          minLines: 3,
                          maxLines: 4,
                          textInputAction: TextInputAction.newline,
                          textCapitalization: TextCapitalization.sentences,
                          decoration: const InputDecoration(
                            labelText: 'Keluhan',
                            hintText: 'Contoh: Mati total',
                          ),
                          validator: validateComplaint,
                        ),
                        const SizedBox(height: 20),
                        const _SectionLabel('Foto kondisi'),
                        const SizedBox(height: 10),
                        if (_photoPath != null) ...[
                          ClipRRect(
                            borderRadius: BorderRadius.circular(16),
                            child: AspectRatio(
                              aspectRatio: 16 / 10,
                              child: Image.file(
                                File(_photoPath!),
                                key: const ValueKey('photo-preview'),
                                fit: BoxFit.cover,
                                errorBuilder: (_, __, ___) => Container(
                                  color: surface,
                                  alignment: Alignment.center,
                                  child: const Icon(
                                    Icons.broken_image_outlined,
                                    color: muted,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 10),
                        ],
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton.icon(
                                key: const ValueKey('photo-camera'),
                                onPressed: () => _pickPhoto(ImageSource.camera),
                                icon: const Icon(
                                  Icons.photo_camera_outlined,
                                  size: 18,
                                ),
                                label: const Text('Kamera'),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: OutlinedButton.icon(
                                key: const ValueKey('photo-gallery'),
                                onPressed: () =>
                                    _pickPhoto(ImageSource.gallery),
                                icon: const Icon(
                                  Icons.photo_library_outlined,
                                  size: 18,
                                ),
                                label: const Text('Galeri'),
                              ),
                            ),
                          ],
                        ),
                        if (_photoPath != null)
                          Align(
                            alignment: Alignment.centerLeft,
                            child: TextButton.icon(
                              key: const ValueKey('photo-remove'),
                              onPressed: _removePhoto,
                              icon: const Icon(
                                Icons.delete_outline_rounded,
                                size: 18,
                              ),
                              label: const Text('Hapus foto'),
                            ),
                          )
                        else
                          const Padding(
                            padding: EdgeInsets.only(top: 6),
                            child: Text(
                              'Opsional. Foto perangkat saat diterima.',
                              style: TextStyle(color: muted, fontSize: 12),
                            ),
                          ),
                        const SizedBox(height: 20),
                        const _SectionLabel('Tanggal dan biaya'),
                        const SizedBox(height: 10),
                        TextFormField(
                          key: const ValueKey('field-date'),
                          controller: _dateController,
                          readOnly: true,
                          showCursor: false,
                          onTap: _pickDate,
                          decoration: const InputDecoration(
                            labelText: 'Tanggal masuk',
                            suffixIcon:
                                Icon(Icons.calendar_today_rounded, size: 20),
                            helperText: 'Tidak boleh lewat dari hari ini.',
                          ),
                          validator: (_) =>
                              validateDateIn(_dateIn, DateTime.now()),
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          key: const ValueKey('field-cost'),
                          controller: _costController,
                          keyboardType: TextInputType.number,
                          textInputAction: TextInputAction.done,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                          ],
                          onFieldSubmitted: (_) => _save(),
                          decoration: const InputDecoration(
                            labelText: 'Estimasi biaya',
                            hintText: '350000',
                            prefixText: 'Rp ',
                            helperText: 'Boleh dikosongkan.',
                          ),
                          validator: validateEstimatedCost,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              _SaveBar(saving: _saving, onSave: _save),
            ],
          ),
        ),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text.toUpperCase(),
      style: const TextStyle(
        color: muted,
        fontSize: 11,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.8,
      ),
    );
  }
}

class _DeviceChip extends StatelessWidget {
  const _DeviceChip({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
    super.key,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final foreground = selected ? Colors.white : ink;

    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(999),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            curve: Curves.easeOut,
            height: 48,
            padding: const EdgeInsets.symmetric(horizontal: 14),
            decoration: BoxDecoration(
              color: selected ? primary : surface,
              borderRadius: BorderRadius.circular(999),
              border: Border.all(color: selected ? primary : outline),
              boxShadow: selected ? null : cardShadows,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, size: 18, color: selected ? Colors.white : muted),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: foreground,
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SaveBar extends StatelessWidget {
  const _SaveBar({required this.saving, required this.onSave});

  final bool saving;
  final VoidCallback onSave;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 16),
      decoration: const BoxDecoration(
        color: canvas,
        border: Border(top: BorderSide(color: outline)),
      ),
      child: SizedBox(
        width: double.infinity,
        child: FilledButton(
          key: const ValueKey('button-save'),
          onPressed: saving ? null : onSave,
          style: FilledButton.styleFrom(
            disabledBackgroundColor: primary.withValues(alpha: 0.72),
            disabledForegroundColor: Colors.white,
          ),
          child: saving
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
              : const Text('Simpan servis'),
        ),
      ),
    );
  }
}
