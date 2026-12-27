import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:flutter/material.dart';

import 'tema.dart';

/// Lembar pengajuan dilipat jadi pesawat kertas lalu terbang ke HRD.
Future<void> terbangkanPengajuan(BuildContext context) async {
  if (context.tanpaGerak) return;
  final lapisan = Overlay.of(context, rootOverlay: true);
  final gerak = AnimationController(
    vsync: lapisan,
    duration: const Duration(milliseconds: 1700),
  );
  final entri = OverlayEntry(
    builder: (context) => AbsorbPointer(
      child: CustomPaint(size: Size.infinite, painter: _PelukisPesawat(gerak, context.warna)),
    ),
  );
  lapisan.insert(entri);
  await gerak.forward();
  entri.remove();
  gerak.dispose();
}

class _PelukisPesawat extends CustomPainter {
  _PelukisPesawat(this.gerak, this.w) : super(repaint: gerak);
  final Animation<double> gerak;
  final Warna w;

  static double _bagian(double t, double a, double b) => ((t - a) / (b - a)).clamp(0.0, 1.0);

  @override
  void paint(Canvas c, Size s) {
    final t = gerak.value;
    final redup = math.min(_bagian(t, 0, .12), 1 - _bagian(t, .85, 1));
    c.drawRect(Offset.zero & s, Paint()..color = w.lautDalam.withValues(alpha: .72 * redup));

    final lipat = Curves.easeInOutCubic.transform(_bagian(t, .1, .42));
    final terbang = Curves.easeInCubic.transform(_bagian(t, .46, .96));

    final awal = Offset(s.width / 2, s.height * .5);
    final kendali = Offset(s.width * .15, s.height * .72);
    final akhir = Offset(s.width + 160, s.height * .1);
    Offset letak(double u) =>
        awal * ((1 - u) * (1 - u)) + kendali * (2 * u * (1 - u)) + akhir * (u * u);

    // Jejak putus-putus.
    final jejak = Paint()
      ..color = Colors.white.withValues(alpha: .75 * redup)
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round;
    for (var u = 0.0; u < terbang - .03; u += .035) {
      c.drawLine(letak(u), letak(u + .014), jejak);
    }

    final p = letak(terbang);
    final arah = letak(math.min(1, terbang + .01)) - p;
    final sudut = terbang == 0 ? 0.0 : math.atan2(arah.dy, arah.dx);
    c.save();
    c.translate(p.dx, p.dy);
    c.rotate(lerpDouble(0, sudut, _bagian(terbang, 0, .12))! - .25 * lipat * (1 - terbang));
    final muncul = Curves.easeOutBack.transform(_bagian(t, 0, .14));
    c.scale(muncul * lerpDouble(1, .75, terbang)!);

    // Empat sudut kertas berpindah menjadi empat titik pesawat.
    Offset titik(Offset a, Offset b) => Offset.lerp(a, b, lipat)!;
    final hidung = titik(const Offset(70, -88), const Offset(88, 0));
    final sayapAtas = titik(const Offset(-70, -88), const Offset(-70, -46));
    final ekor = titik(const Offset(-70, 88), const Offset(-42, 0));
    final sayapBawah = titik(const Offset(70, 88), const Offset(-62, 40));
    c.drawPath(
      Path()..addPolygon([hidung, sayapAtas, ekor, sayapBawah], true),
      Paint()..color = Colors.white,
    );
    if (lipat > .5) {
      c.drawPath(
        Path()..addPolygon([hidung, ekor, sayapBawah], true),
        Paint()..color = const Color(0xFFC9DCDD).withValues(alpha: (lipat - .5) * 2),
      );
    }
    c.drawLine(hidung, sayapAtas,
        Paint()
          ..color = Warna.siang.merahTua
          ..strokeWidth = lerpDouble(16, 3, lipat)!);
    c.restore();
  }

  @override
  bool shouldRepaint(_PelukisPesawat lama) => false;
}
