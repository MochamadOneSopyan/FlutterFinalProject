import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../data/akun.dart';
import 'tema.dart';

/// Cap karet dengan tinta yang tidak rata.
class Stempel extends StatelessWidget {
  const Stempel(this.status, {super.key, this.ukuran = 22, this.selesai = false});

  final StatusCuti status;
  final double ukuran;
  final bool selesai;

  static String teks(StatusCuti s, {bool selesai = false}) => switch (s) {
        StatusCuti.menunggu => 'Menunggu',
        StatusCuti.disetujui => selesai ? 'Selesai' : 'Disetujui',
        StatusCuti.ditolak => 'Ditolak',
        StatusCuti.belumAda => 'Belum ada',
      };

  static Color warna(StatusCuti s, Warna w) => switch (s) {
        StatusCuti.disetujui => w.hijau,
        StatusCuti.ditolak => w.merah,
        _ => w.tintaRedup,
      };

  @override
  Widget build(BuildContext context) {
    final w = context.warna;
    final tinta = warna(status, w);
    return Transform.rotate(
      angle: status == StatusCuti.menunggu ? -.05 : -.14,
      child: CustomPaint(
        foregroundPainter: _Aus(w.kertas),
        child: Container(
          padding: EdgeInsets.all(ukuran * .14),
          decoration: BoxDecoration(
            border: Border.all(color: tinta, width: ukuran * .13),
            borderRadius: BorderRadius.circular(ukuran * .32),
          ),
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: ukuran * .5, vertical: ukuran * .18),
            decoration: BoxDecoration(
              border: Border.all(color: tinta, width: 1.2),
              borderRadius: BorderRadius.circular(ukuran * .16),
            ),
            child: Text(
              teks(status, selesai: selesai),
              maxLines: 1,
              textScaler: TextScaler.noScaling,
              style: slab.copyWith(fontSize: ukuran, color: tinta),
            ),
          ),
        ),
      ),
    );
  }
}

/// Bintik sewarna kertas di atas tinta.
class _Aus extends CustomPainter {
  _Aus(this.kertas);
  final Color kertas;

  @override
  void paint(Canvas c, Size s) {
    final acak = math.Random(3);
    final kuas = Paint()..color = kertas.withValues(alpha: .7);
    for (var i = 0; i < s.width * s.height / 90; i++) {
      c.drawCircle(
        Offset(acak.nextDouble() * s.width, acak.nextDouble() * s.height),
        .3 + acak.nextDouble() * .8,
        kuas,
      );
    }
  }

  @override
  bool shouldRepaint(_Aus lama) => lama.kertas != kertas;
}

/// Stempel yang dihantamkan ke kertas saat pertama muncul.
class HantamStempel extends StatelessWidget {
  const HantamStempel({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (context.tanpaGerak) return child;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 340),
      curve: Curves.easeInCubic,
      builder: (_, t, anak) => Opacity(
        opacity: (t * 2).clamp(0, 1),
        child: Transform.scale(scale: 2.6 - 1.6 * t, child: anak),
      ),
      child: child,
    );
  }
}
