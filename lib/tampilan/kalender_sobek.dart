import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'lembar.dart';
import 'tema.dart';

/// Hanya menang kalau jari bergerak ke bawah, jadi halaman tetap bisa digulir
/// ke atas dari kalender.
class _TarikKeBawah extends VerticalDragGestureRecognizer {
  @override
  bool hasSufficientGlobalDistanceToAccept(PointerDeviceKind jenis, double? ambang) =>
      globalDistanceMoved > computeHitSlop(jenis, gestureSettings) * .8;
}

/// Kalender sobek. Tarik lembar teratas ke bawah, atau ketuk, untuk menyobeknya.
class KalenderSobek extends StatefulWidget {
  const KalenderSobek({
    super.key,
    required this.depan,
    required this.belakang,
    required this.onSobek,
    required this.label,
    this.tumpukan = 6,
    this.ukuran = const Size(216, 252),
  });

  final Widget depan, belakang;

  /// Dipanggil setelah lembar jatuh. [depan] sebaiknya diganti di sini.
  final VoidCallback onSobek;

  /// Label tombol untuk pembaca layar.
  final String label;

  /// Banyaknya lembar yang terlihat di bawah lembar teratas.
  final int tumpukan;
  final Size ukuran;

  @override
  State<KalenderSobek> createState() => _KalenderSobekState();
}

class _KalenderSobekState extends State<KalenderSobek> with SingleTickerProviderStateMixin {
  late final _gerak = AnimationController(vsync: this);
  double _tarik = 0, _miring = 0, _lepasDari = 0;
  bool _jatuh = false;

  static const _batas = 90.0;

  @override
  void dispose() {
    _gerak.dispose();
    super.dispose();
  }

  Future<void> _sobek() async {
    if (_jatuh) return;
    HapticFeedback.mediumImpact();
    if (context.tanpaGerak) {
      widget.onSobek();
      return;
    }
    setState(() {
      _jatuh = true;
      if (_miring == 0) _miring = .5;
    });
    _gerak.duration = const Duration(milliseconds: 620);
    await _gerak.forward(from: 0);
    if (!mounted) return;
    widget.onSobek();
    setState(() {
      _jatuh = false;
      _tarik = _miring = 0;
      _gerak.value = 0;
    });
  }

  Future<void> _lepas() async {
    if (_tarik >= _batas) return _sobek();
    _lepasDari = _tarik;
    _gerak.duration = const Duration(milliseconds: 260);
    void ikut() => setState(
        () => _tarik = _lepasDari * (1 - Curves.easeOutBack.transform(_gerak.value)));
    _gerak.addListener(ikut);
    await _gerak.forward(from: 0).orCancel.catchError((_) {});
    _gerak.removeListener(ikut);
    if (mounted) _gerak.value = 0;
  }

  @override
  Widget build(BuildContext context) {
    final w = context.warna;
    final Size(:width, :height) = widget.ukuran;
    final lapis = widget.tumpukan.clamp(0, 7);

    return Semantics(
      button: true,
      label: widget.label,
      onTap: _sobek,
      excludeSemantics: true,
      child: MouseRegion(
        cursor: SystemMouseCursors.grab,
        child: RawGestureDetector(
          gestures: {
            _TarikKeBawah: GestureRecognizerFactoryWithHandlers<_TarikKeBawah>(
              _TarikKeBawah.new,
              (r) => r
                ..onUpdate = (d) {
                  if (_jatuh || _gerak.isAnimating) return;
                  setState(() {
                    _tarik = (_tarik + d.delta.dy).clamp(0, 170);
                    _miring = ((d.localPosition.dx / width) - .5) * 1.4;
                  });
                }
                ..onEnd = ((_) => _jatuh ? null : _lepas()),
            ),
            TapGestureRecognizer: GestureRecognizerFactoryWithHandlers<TapGestureRecognizer>(
              TapGestureRecognizer.new,
              (r) => r.onTap = _sobek,
            ),
          },
          child: SizedBox(
            width: width,
            height: height + 14,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                for (var i = lapis; i > 0; i--)
                  Positioned(
                    top: 10 + i * 1.8,
                    left: 0,
                    width: width,
                    height: height,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: i.isEven ? w.kertas : w.kertasRedup,
                        borderRadius: BorderRadius.circular(5),
                        border: Border.all(color: w.garis, width: .8),
                        boxShadow: i == lapis
                            ? const [
                                BoxShadow(
                                    color: Color(0x4004222B), blurRadius: 24, offset: Offset(0, 14))
                              ]
                            : null,
                      ),
                    ),
                  ),
                Positioned(
                  top: 10,
                  width: width,
                  height: height,
                  child: ClipPath(clipper: const TepiSobek(), child: widget.belakang),
                ),
                Positioned(
                  top: 10,
                  width: width,
                  height: height,
                  child: AnimatedBuilder(
                    animation: _gerak,
                    builder: (_, anak) => _lembarAtas(anak!),
                    child: PhysicalShape(
                      clipper: const TepiSobek(),
                      clipBehavior: Clip.antiAlias,
                      color: w.kertas,
                      elevation: _tarik > 0 || _jatuh ? 8 : 0,
                      child: widget.depan,
                    ),
                  ),
                ),
                Positioned(top: 0, left: -5, right: -5, height: 22, child: _jilid(w)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _lembarAtas(Widget anak) {
    final t = (_tarik / 170).clamp(0.0, 1.0);
    final p = _jatuh ? Curves.easeIn.transform(_gerak.value) : 0.0;
    final m = Matrix4.identity()
      ..setEntry(3, 2, .0014)
      ..translateByDouble(_miring * 120 * p, _tarik * .28 + p * 620, 0, 1)
      ..rotateX(-.55 * t * (1 - p))
      ..rotateZ(-_miring * (.1 * t + 1.1 * p));
    return Opacity(
      opacity: (1 - math.max(0, p - .55) / .45).clamp(0, 1),
      child: Transform(transform: m, alignment: Alignment.topCenter, child: anak),
    );
  }

  Widget _jilid(Warna w) => DecoratedBox(
        decoration: BoxDecoration(
          color: w.lautDalam,
          borderRadius: BorderRadius.circular(5),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            for (var i = 0; i < 2; i++)
              Container(
                width: 34,
                height: 4,
                decoration: BoxDecoration(
                  color: const Color(0xFFC4D3D5),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
          ],
        ),
      );
}
