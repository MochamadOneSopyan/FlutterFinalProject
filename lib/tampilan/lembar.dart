import 'package:flutter/material.dart';

import '../data/tanggal.dart';
import 'tema.dart';

/// Tepi atas bergerigi seperti kertas yang disobek dari jilidnya.
class TepiSobek extends CustomClipper<Path> {
  const TepiSobek({this.gigi = 5, this.sudut = 6});
  final double gigi, sudut;

  @override
  Path getClip(Size s) {
    final n = (s.width / (gigi * 1.6)).round().clamp(4, 400);
    final l = s.width / n;
    final p = Path()..moveTo(0, gigi * .6);
    for (var i = 0; i < n; i++) {
      final naik = i.isEven ? 0.0 : gigi * (.55 + (i * 7 % 5) * .09);
      p.lineTo((i + .5) * l, naik);
    }
    return p
      ..lineTo(s.width, gigi * .6)
      ..lineTo(s.width, s.height - sudut)
      ..quadraticBezierTo(s.width, s.height, s.width - sudut, s.height)
      ..lineTo(sudut, s.height)
      ..quadraticBezierTo(0, s.height, 0, s.height - sudut)
      ..close();
  }

  @override
  bool shouldReclip(TepiSobek lama) => lama.gigi != gigi || lama.sudut != sudut;
}

/// Selembar kertas, wadah utama isi halaman.
class Lembar extends StatelessWidget {
  const Lembar({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.fromLTRB(20, 24, 20, 20),
    this.warna,
    this.onTap,
  });

  final Widget child;
  final EdgeInsets padding;
  final Color? warna;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => PhysicalShape(
        clipper: const TepiSobek(),
        clipBehavior: Clip.antiAlias,
        color: warna ?? context.warna.kertas,
        elevation: 5,
        shadowColor: const Color(0xFF04222B),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: onTap,
            child: Padding(padding: padding, child: child),
          ),
        ),
      );
}

/// Muka kalender sobek: pita merah, angka besar, lalu keterangan.
class MukaKalender extends StatelessWidget {
  const MukaKalender({
    super.key,
    required this.pita,
    required this.angka,
    required this.judul,
    this.catatan = '',
    this.merah = false,
  });

  factory MukaKalender.tanggal(DateTime d, {String catatan = '', bool merah = false}) =>
      MukaKalender(
        pita: '${namaBulan[d.month - 1]} ${d.year}',
        angka: '${d.day}',
        judul: namaHari[d.weekday - 1],
        catatan: catatan,
        merah: merah,
      );

  final String pita, angka, judul, catatan;
  final bool merah;

  @override
  Widget build(BuildContext context) {
    final w = context.warna;
    return ColoredBox(
      color: w.kertas,
      child: Column(
        children: [
          Container(
            width: double.infinity,
            color: w.merahTua,
            padding: const EdgeInsets.fromLTRB(8, 18, 8, 8),
            child: Text(
              pita,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: slab.copyWith(fontSize: 17, color: Colors.white),
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 4, 12, 0),
              child: FittedBox(
                child: Text(
                  angka,
                  style: slab.copyWith(fontSize: 120, height: 1.05, color: merah ? w.merah : w.tinta),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 14),
            child: Column(
              children: [
                Text(
                  judul,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 18,
                    height: 1.25,
                    fontWeight: FontWeight.w800,
                    color: merah ? w.merah : w.tinta,
                  ),
                ),
                if (catatan.isNotEmpty)
                  Text(
                    catatan,
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 13, height: 1.3, color: w.tintaRedup),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Lembar tanggal kecil untuk deretan hari.
class LembarMini extends StatelessWidget {
  const LembarMini(
    this.tanggal, {
    super.key,
    this.pita,
    this.merah = false,
    this.lebar = 46,
    this.latar,
  });

  final DateTime tanggal;
  final Color? pita, latar;
  final bool merah;
  final double lebar;

  @override
  Widget build(BuildContext context) {
    final w = context.warna;
    return Container(
      width: lebar,
      height: lebar * 1.24,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: latar ?? w.kertas,
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: w.garis),
      ),
      child: Column(
        children: [
          Container(height: lebar * .15, color: pita ?? w.merahTua),
          Expanded(
            child: MediaQuery.withNoTextScaling(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text('${tanggal.day}',
                      style: slab.copyWith(
                          fontSize: lebar * .44, height: 1.05, color: merah ? w.merah : w.tinta)),
                  Text(hariPendek(tanggal),
                      style: TextStyle(
                          fontSize: (lebar * .25).clamp(10, 14),
                          height: 1.2,
                          fontWeight: FontWeight.w600,
                          color: merah ? w.merah : w.tintaRedup)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
