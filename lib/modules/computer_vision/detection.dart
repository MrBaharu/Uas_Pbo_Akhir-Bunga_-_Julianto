import 'dart:math';

/// Satu hasil deteksi. x,y = titik tengah kotak (koordinat gambar asli).
class Detection {
  const Detection({
    required this.x,
    required this.y,
    required this.w,
    required this.h,
    required this.confidence,
    required this.classIndex,
  });

  final double x;
  final double y;
  final double w;
  final double h;
  final double confidence;
  final int classIndex;

  double get left => x - (w / 2);
  double get top => y - (h / 2);
  double get right => x + (w / 2);
  double get bottom => y + (h / 2);
  double get area => max(0.0, w) * max(0.0, h);
}
