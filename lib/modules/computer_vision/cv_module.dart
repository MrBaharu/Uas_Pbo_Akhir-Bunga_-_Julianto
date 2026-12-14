import 'dart:io';
import 'dart:math';

import 'package:elektro/core/module_back_button.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import 'detection.dart';
import 'sign_detector.dart';

/// Modul Computer Vision: deteksi bahasa isyarat (a, b, ilu).
class CvModule extends StatelessWidget {
  const CvModule({super.key});

  @override
  Widget build(BuildContext context) {
    // Tema bawaan Material 3 seperti pada praktikum pertemuan 8.
    return Theme(data: ThemeData(useMaterial3: true), child: const _CvScreen());
  }
}

class _CvScreen extends StatefulWidget {
  const _CvScreen();

  @override
  State<_CvScreen> createState() => _CvScreenState();
}

class _CvScreenState extends State<_CvScreen> {
  final SignDetector _detector = SignDetector();
  final ImagePicker _picker = ImagePicker();

  File? _image;
  List<Detection> _detections = <Detection>[];
  int _originalWidth = 0;
  int _originalHeight = 0;
  bool _loadingModel = true;
  bool _processing = false;
  String? _modelError;
  String? _message;

  @override
  void initState() {
    super.initState();
    _loadModel();
  }

  @override
  void dispose() {
    _detector.dispose();
    super.dispose();
  }

  Future<void> _loadModel() async {
    setState(() {
      _loadingModel = true;
      _modelError = null;
    });
    final String? error = await _detector.load();
    if (!mounted) return;
    setState(() {
      _modelError = error;
      _loadingModel = false;
    });
  }

  Future<void> _pickImage(ImageSource source) async {
    if (_processing) return;
    try {
      final XFile? picked = await _picker.pickImage(source: source);
      if (picked == null || !mounted) return;

      final File file = File(picked.path);
      final bytes = await file.readAsBytes();
      final DecodedImage? decoded = _detector.decode(bytes);
      if (decoded == null) {
        if (!mounted) return;
        setState(() => _message = 'Gambar tidak dapat dibaca.');
        return;
      }

      setState(() {
        _image = file;
        _originalWidth = decoded.width;
        _originalHeight = decoded.height;
        _detections = <Detection>[];
        _message = null;
        _processing = true;
      });

      // Beri kesempatan UI menampilkan indikator loading sebelum inferensi.
      await Future<void>.delayed(const Duration(milliseconds: 80));

      List<Detection> results = <Detection>[];
      String? message;
      try {
        results = _detector.detect(decoded);
        if (results.isEmpty) message = 'Tidak ada gerakan terdeteksi.';
      } catch (e) {
        message = 'Deteksi gagal: $e';
      }

      if (!mounted) return;
      setState(() {
        _detections = results;
        _message = message;
        _processing = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _processing = false;
        _message = 'Gagal memilih gambar: $e';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool canPick = !_loadingModel && !_processing && _modelError == null;
    return Scaffold(
      appBar: AppBar(
        leading: const ModuleBackButton(),
        title: const Text('Deteksi Bahasa Isyarat'),
      ),
      body: Column(
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.all(8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: <Widget>[
                ElevatedButton.icon(
                  onPressed: canPick ? () => _pickImage(ImageSource.gallery) : null,
                  icon: const Icon(Icons.photo_library_rounded),
                  label: const Text('Gallery'),
                ),
                ElevatedButton.icon(
                  onPressed: canPick ? () => _pickImage(ImageSource.camera) : null,
                  icon: const Icon(Icons.photo_camera_rounded),
                  label: const Text('Camera'),
                ),
              ],
            ),
          ),
          if (_loadingModel) const LinearProgressIndicator(),
          if (_modelError != null) _ErrorBanner(message: _modelError!, onRetry: _loadModel),
          Expanded(child: _buildImageArea()),
          _buildResultBar(),
        ],
      ),
    );
  }

  Widget _buildImageArea() {
    final File? image = _image;
    if (image == null || _originalWidth == 0 || _originalHeight == 0) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            _message ?? 'No Image',
            textAlign: TextAlign.center,
          ),
        ),
      );
    }

    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final double widgetWidth = constraints.maxWidth;
        final double widgetHeight = constraints.maxHeight;
        final double imageAspect = _originalWidth / _originalHeight;
        final double widgetAspect = widgetWidth / widgetHeight;

        double displayWidth;
        double displayHeight;
        double offsetX = 0;
        double offsetY = 0;

        if (imageAspect > widgetAspect) {
          displayWidth = widgetWidth;
          displayHeight = widgetWidth / imageAspect;
          offsetY = (widgetHeight - displayHeight) / 2;
        } else {
          displayHeight = widgetHeight;
          displayWidth = widgetHeight * imageAspect;
          offsetX = (widgetWidth - displayWidth) / 2;
        }

        final double scaleX = displayWidth / _originalWidth;
        final double scaleY = displayHeight / _originalHeight;

        return Stack(
          children: <Widget>[
            Positioned.fill(
              child: Image.file(image, fit: BoxFit.contain),
            ),
            ..._detections.map((Detection d) {
              // Batasi kotak agar tidak keluar dari gambar.
              final double l = max(0.0, d.left);
              final double t = max(0.0, d.top);
              final double r = min(_originalWidth.toDouble(), d.right);
              final double b = min(_originalHeight.toDouble(), d.bottom);
              if (r <= l || b <= t) return const SizedBox.shrink();

              final double boxLeft = l * scaleX + offsetX;
              final double boxTop = t * scaleY + offsetY;
              final String label =
                  '${_detector.labelOf(d.classIndex)} ${(d.confidence * 100).toStringAsFixed(1)}%';

              return Positioned(
                left: boxLeft,
                top: boxTop,
                width: (r - l) * scaleX,
                height: (b - t) * scaleY,
                child: IgnorePointer(
                  child: Container(
                    decoration: BoxDecoration(border: Border.all(color: Colors.red, width: 2)),
                    child: Align(
                      alignment: Alignment.topLeft,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.topLeft,
                        child: Container(
                          color: Colors.red,
                          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                          child: Text(
                            label,
                            maxLines: 1,
                            softWrap: false,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              );
            }),
            if (_processing)
              Positioned.fill(
                child: ColoredBox(
                  color: Colors.black.withValues(alpha: 0.35),
                  child: const Center(child: CircularProgressIndicator()),
                ),
              ),
          ],
        );
      },
    );
  }

  Widget _buildResultBar() {
    if (_image == null) return const SizedBox.shrink();
    return SafeArea(
      top: false,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
        child: _detections.isEmpty
            ? Text(
                _processing ? 'Memproses gambar...' : (_message ?? ''),
                textAlign: TextAlign.center,
              )
            : SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: _detections.map((Detection d) {
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: Chip(
                        avatar: const Icon(Icons.sign_language_rounded, size: 18),
                        label: Text(
                          '${_detector.labelOf(d.classIndex)} • ${(d.confidence * 100).toStringAsFixed(1)}%',
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
      ),
    );
  }
}

class _ErrorBanner extends StatelessWidget {
  const _ErrorBanner({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.red.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.red.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            message,
            maxLines: 5,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(color: Colors.red.shade900, fontSize: 13),
          ),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(onPressed: onRetry, child: const Text('Muat ulang model')),
          ),
        ],
      ),
    );
  }
}
