import 'dart:math';
import 'dart:typed_data';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:image/image.dart' as img;
import 'package:tflite_flutter/tflite_flutter.dart';

import 'detection.dart';

/// Hasil gambar yang sudah didecode (orientasi sudah dikoreksi).
class DecodedImage {
  const DecodedImage(this.image, this.width, this.height);

  final img.Image image;
  final int width;
  final int height;
}

/// Mengelola model TFLite: load, preprocess, inferensi, decode, dan NMS.
class SignDetector {
  static const int inputSize = 640;
  static const double confThreshold = 0.40;
  static const double iouThreshold = 0.50;
  static const String modelAsset = 'assets/best.tflite';
  static const String labelsAsset = 'assets/labels.txt';

  Interpreter? _interpreter;
  List<String> labels = <String>[];

  bool get isReady => _interpreter != null;

  /// Mengembalikan pesan error (null jika sukses).
  Future<String?> load() async {
    String? error;
    try {
      _interpreter = await Interpreter.fromAsset(modelAsset);
      debugPrint('MODEL LOADED');
      debugPrint('Input : ${_interpreter!.getInputTensor(0).shape}');
      debugPrint('Output: ${_interpreter!.getOutputTensor(0).shape}');
    } catch (e) {
      _interpreter = null;
      error = 'Model tidak dapat dimuat. Pastikan file assets/best.tflite sudah '
          'disalin ke folder assets lalu jalankan ulang aplikasi.\n($e)';
    }

    try {
      final String data = await rootBundle.loadString(labelsAsset);
      labels = data
          .split('\n')
          .map((String e) => e.trim())
          .where((String e) => e.isNotEmpty)
          .toList();
    } catch (e) {
      labels = <String>[];
      debugPrint('ERROR LOAD LABELS: $e');
    }
    return error;
  }

  void dispose() {
    _interpreter?.close();
    _interpreter = null;
  }

  String labelOf(int index) {
    return index >= 0 && index < labels.length ? labels[index] : 'class_$index';
  }

  DecodedImage? decode(Uint8List bytes) {
    final img.Image? raw = img.decodeImage(bytes);
    if (raw == null) return null;
    final img.Image fixed = img.bakeOrientation(raw);
    return DecodedImage(fixed, fixed.width, fixed.height);
  }

  Float32List _preprocess(img.Image image) {
    // Resize langsung ke 640x640 (sama seperti praktikum).
    final img.Image resized = img.copyResize(image, width: inputSize, height: inputSize);
    final Float32List input = Float32List(inputSize * inputSize * 3);
    int index = 0;
    for (int y = 0; y < inputSize; y++) {
      for (int x = 0; x < inputSize; x++) {
        final img.Pixel pixel = resized.getPixel(x, y);
        input[index++] = pixel.r / 255.0;
        input[index++] = pixel.g / 255.0;
        input[index++] = pixel.b / 255.0;
      }
    }
    return input;
  }

  /// Menjalankan deteksi. Dilempar Exception bila model belum siap.
  List<Detection> detect(DecodedImage decoded) {
    final Interpreter? interpreter = _interpreter;
    if (interpreter == null) {
      throw Exception('Model belum siap.');
    }

    final Float32List input = _preprocess(decoded.image);

    // Output YOLO umumnya [1, 4 + jumlahKelas, kandidat] (mis. [1, 7, 8400]).
    final List<int> shape = interpreter.getOutputTensor(0).shape;
    if (shape.length != 3) {
      throw Exception('Bentuk output model tidak didukung: $shape');
    }
    final int rows = shape[1];
    final int cols = shape[2];
    final bool channelFirst = rows < cols;
    final int fields = channelFirst ? rows : cols;
    final int candidates = channelFirst ? cols : rows;
    final int numClasses = fields - 4;
    if (numClasses <= 0) {
      throw Exception('Jumlah kelas pada output model tidak valid: $shape');
    }

    final List<List<List<double>>> output = List<List<List<double>>>.generate(
      1,
      (_) => List<List<double>>.generate(
        rows,
        (_) => List<double>.filled(cols, 0.0),
      ),
    );

    interpreter.run(input.reshape(<int>[1, inputSize, inputSize, 3]), output);

    double value(int field, int i) => channelFirst ? output[0][field][i] : output[0][i][field];

    // 1. Kumpulkan kandidat di atas threshold.
    final List<List<double>> raw = <List<double>>[]; // x, y, w, h, score, class
    for (int i = 0; i < candidates; i++) {
      double maxScore = 0.0;
      int classIndex = -1;
      for (int c = 0; c < numClasses; c++) {
        final double score = value(4 + c, i);
        if (score > maxScore) {
          maxScore = score;
          classIndex = c;
        }
      }
      if (classIndex < 0 || maxScore < confThreshold) continue;
      raw.add(<double>[value(0, i), value(1, i), value(2, i), value(3, i), maxScore, classIndex.toDouble()]);
    }

    // 2. Tentukan skala koordinat: ternormalisasi (0..1) atau piksel 640.
    final bool normalized = raw.every(
      (List<double> r) => r[0].abs() <= 1.5 && r[1].abs() <= 1.5,
    );
    final double sx = normalized ? decoded.width.toDouble() : decoded.width / inputSize;
    final double sy = normalized ? decoded.height.toDouble() : decoded.height / inputSize;

    final List<Detection> results = <Detection>[];
    for (final List<double> r in raw) {
      final double w = max(0.0, r[2] * sx);
      final double h = max(0.0, r[3] * sy);
      if (w <= 1 || h <= 1) continue;
      results.add(Detection(
        x: r[0] * sx,
        y: r[1] * sy,
        w: w,
        h: h,
        confidence: r[4],
        classIndex: r[5].toInt(),
      ));
    }

    final List<Detection> finalDetections = nonMaxSuppression(results);
    debugPrint('Raw detections : ${results.length}');
    debugPrint('Final detections : ${finalDetections.length}');
    return finalDetections;
  }

  List<Detection> nonMaxSuppression(List<Detection> boxes) {
    if (boxes.isEmpty) return <Detection>[];
    final List<Detection> sorted = List<Detection>.of(boxes)
      ..sort((Detection a, Detection b) => b.confidence.compareTo(a.confidence));

    final List<Detection> selected = <Detection>[];
    for (final Detection box in sorted) {
      bool keep = true;
      for (final Detection existing in selected) {
        if (box.classIndex != existing.classIndex) continue;
        if (iou(box, existing) > iouThreshold) {
          keep = false;
          break;
        }
      }
      if (keep) selected.add(box);
    }
    return selected;
  }

  double iou(Detection a, Detection b) {
    final double x1 = max(a.left, b.left);
    final double y1 = max(a.top, b.top);
    final double x2 = min(a.right, b.right);
    final double y2 = min(a.bottom, b.bottom);
    final double intersection = max(0.0, x2 - x1) * max(0.0, y2 - y1);
    final double union = a.area + b.area - intersection;
    if (union <= 0) return 0.0;
    return intersection / union;
  }
}
