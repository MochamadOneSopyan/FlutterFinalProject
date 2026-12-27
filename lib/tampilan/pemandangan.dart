import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import 'tema.dart';

/// Teluk dengan gunung, perahu jukung, dan ombak yang terus bergerak. Tepi
/// bawahnya sewarna laut dalam, jadi menyambung dengan isi halaman.
class Pemandangan extends StatefulWidget {
  const Pemandangan({super.key, this.cakrawala = .62});

  /// Letak garis laut, 0 di atas dan 1 di bawah.
  final double cakrawala;

  @override
  State<Pemandangan> createState() => _PemandanganState();
}

class _PemandanganState extends State<Pemandangan> with SingleTickerProviderStateMixin {
  final _detik = ValueNotifier<double>(4);
  late final Ticker _detak = createTicker((t) => _detik.value = 4 + t.inMicroseconds / 1e6);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (context.tanpaGerak) {
      _detak.stop();
    } else if (!_detak.isActive) {
      _detak.start();
    }
  }

  @override
  void dispose() {
    _detak.dispose();
    _detik.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
        child: RepaintBoundary(
          child: CustomPaint(
            size: Size.infinite,
            painter: _PelukisTeluk(_detik, context.warna, widget.cakrawala),
          ),
        ),
      );
}

class _PelukisTeluk extends CustomPainter {
  _PelukisTeluk(this.detik, this.w, this.cakrawala) : super(repaint: detik);
  final ValueNotifier<double> detik;
  final Warna w;
  final double cakrawala;

  @override
  void paint(Canvas c, Size s) {
    final t = detik.value;
    final gl = s.height * cakrawala;
    c.clipRect(Offset.zero & s);

    c.drawRect(
      Rect.fromLTRB(0, 0, s.width, gl + 2),
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [w.langitAtas, w.langitBawah],
        ).createShader(Rect.fromLTRB(0, 0, s.width, gl)),
    );

    // Di kepala halaman yang pendek, matahari terbenam di balik bukit supaya
    // tidak menabrak judul dan tombol akun.
    final surya =
        s.height > 320 ? Offset(s.width * .89, gl * .42) : Offset(s.width * .62, gl * .86);
    w.malam ? _malam(c, s, gl, surya, t) : _siang(c, surya);
    _awan(c, s, gl, t);
    _gunung(c, s, gl);
    _laut(c, s, gl, surya, t);
  }

  void _siang(Canvas c, Offset p) {
    for (final (r, a) in [(78.0, .14), (56.0, .22)]) {
      c.drawCircle(p, r, Paint()..color = w.matahari.withValues(alpha: a));
    }
    c.drawCircle(p, 36, Paint()..color = w.matahari);
  }

  void _malam(Canvas c, Size s, double gl, Offset p, double t) {
    final acak = math.Random(7);
    for (var i = 0; i < 60; i++) {
      final kedip = .45 + .4 * math.sin(t * 1.3 + i);
      c.drawCircle(
        Offset(acak.nextDouble() * s.width, acak.nextDouble() * gl * .8),
        .6 + acak.nextDouble() * 1.1,
        Paint()..color = Colors.white.withValues(alpha: kedip.clamp(.1, .9)),
      );
    }
    final bulan = Path()..addOval(Rect.fromCircle(center: p, radius: 26));
    final gigit = Path()
      ..addOval(Rect.fromCircle(center: p.translate(-12, -7), radius: 23));
    c.drawPath(Path.combine(PathOperation.difference, bulan, gigit), Paint()..color = w.matahari);
  }

  void _awan(Canvas c, Size s, double gl, double t) {
    for (final (x, y, u, v) in [(.12, .3, 1.0, 5.0), (.58, .2, .7, 3.4), (.9, .62, .55, 4.2)]) {
      final lebar = s.width + 200;
      final px = (x * lebar + t * v) % lebar - 100;
      final kuas = Paint()..color = w.awan.withValues(alpha: w.malam ? .55 : .85);
      c.save();
      c.translate(px, gl * y);
      c.scale(u);
      c.drawPath(
        Path()
          ..addRRect(RRect.fromLTRBR(-48, 0, 52, 18, const Radius.circular(9)))
          ..addOval(const Rect.fromLTWH(-30, -16, 36, 34))
          ..addOval(const Rect.fromLTWH(-6, -24, 42, 42)),
        kuas,
      );
      c.restore();
    }
  }

  void _gunung(Canvas c, Size s, double gl) {
    // Gunung berapi di kejauhan. Lebarnya dibatasi supaya wajar di layar lebar.
    final lebar = math.min(s.width * 1.1, 620.0);
    final tinggi = math.min(gl * .5, 170.0);
    final x = s.width * .3;
    c.drawPath(
      Path()
        ..moveTo(x - lebar * .5, gl)
        ..quadraticBezierTo(x - lebar * .16, gl - tinggi * .35, x - lebar * .05, gl - tinggi)
        ..quadraticBezierTo(x, gl - tinggi * .93, x + lebar * .045, gl - tinggi * .98)
        ..quadraticBezierTo(x + lebar * .17, gl - tinggi * .32, x + lebar * .52, gl)
        ..close(),
      Paint()..color = w.gunungJauh,
    );
    final bukit = Path()..moveTo(0, gl + 1);
    for (double i = 0; i <= s.width + 6; i += 6) {
      final n = math.sin(i * .011 + .6) * .5 + math.sin(i * .027) * .28 + .72;
      final turun = 1 - math.exp(-math.pow((i - s.width * .72) / 150, 2)) * .85;
      bukit.lineTo(i, gl - tinggi * .24 * n * turun);
    }
    bukit
      ..lineTo(s.width, gl + 1)
      ..close();
    c.drawPath(bukit, Paint()..color = w.gunungDekat);
  }

  void _laut(Canvas c, Size s, double gl, Offset surya, double t) {
    final dalam = s.height - gl;
    c.drawRect(Rect.fromLTRB(0, gl, s.width, s.height), Paint()..color = w.lautAtas);

    // Pantulan matahari atau bulan.
    for (var i = 0; i < 5; i++) {
      final l = 58.0 - i * 8 + math.sin(t * 1.4 + i * 1.7) * 9;
      c.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(center: Offset(surya.dx, gl + 6 + i * 6), width: l, height: 2.4),
          const Radius.circular(2),
        ),
        Paint()..color = w.matahari.withValues(alpha: .6 - i * .09),
      );
    }

    _ombak(c, s, gl + dalam * .26, 5, .018, t * .7, w.lautTengah);
    _jukung(c, Offset(s.width * .87 + math.sin(t * .12) * 12, gl + dalam * .26), t,
        s.height > 320 ? 1 : .72);
    _ombak(c, s, gl + dalam * .5, 7, .014, -t * .9, w.laut);
    _ombak(c, s, gl + dalam * .8, 8, .011, t * 1.1, w.lautDalam);
  }

  void _ombak(Canvas c, Size s, double y, double tinggi, double rapat, double geser, Color warna) {
    final p = Path()..moveTo(0, s.height);
    for (double x = 0; x <= s.width + 8; x += 8) {
      p.lineTo(x, y + math.sin(x * rapat + geser) * tinggi + math.sin(x * rapat * 2.3 - geser) * 2);
    }
    p
      ..lineTo(s.width, s.height)
      ..close();
    c.drawPath(p, Paint()..color = warna);
  }

  void _jukung(Canvas c, Offset p, double t, double besar) {
    c.save();
    c.translate(p.dx, p.dy + math.sin(t * 1.2) * 2.5);
    c.rotate(math.sin(t * .9) * .045);
    if (besar < 1) c.scale(besar);
    final kayu = Paint()..color = w.malam ? const Color(0xFF0A1C26) : const Color(0xFF12303A);
    c.drawPath(
      Path()
        ..moveTo(-34, -7)
        ..quadraticBezierTo(0, 12, 38, -10)
        ..quadraticBezierTo(2, -1, -34, -7)
        ..close(),
      kayu,
    );
    final layar = Path()
      ..moveTo(-3, -5)
      ..lineTo(-15, -62)
      ..quadraticBezierTo(20, -44, 27, -14)
      ..close();
    c.drawPath(layar, Paint()..color = w.malam ? const Color(0xFFD8E4E4) : Colors.white);
    c.save();
    c.clipPath(layar);
    c.drawRect(const Rect.fromLTRB(-20, -66, 30, -37), Paint()..color = w.merahTua);
    c.restore();
    c.drawLine(const Offset(-1, 0), const Offset(-15, -64), kayu..strokeWidth = 2);
    // Cadik.
    c.drawLine(const Offset(-24, 5), const Offset(26, 5), kayu..strokeWidth = 2);
    c.restore();
  }

  @override
  bool shouldRepaint(_PelukisTeluk lama) => lama.w != w || lama.cakrawala != cakrawala;
}
