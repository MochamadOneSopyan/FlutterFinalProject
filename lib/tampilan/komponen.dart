import 'package:flutter/material.dart';

import '../data/akun.dart';
import '../data/layanan.dart';
import '../kendali.dart';
import 'lembar.dart';
import 'pemandangan.dart';
import 'tema.dart';

const lebarIsi = 560.0;

void beriTahu(BuildContext context, String pesan) => ScaffoldMessenger.of(context)
  ..hideCurrentSnackBar()
  ..showSnackBar(SnackBar(content: Text(pesan)));

/// Halaman yang diawali pemandangan lalu berlanjut ke dalam laut.
class HalamanLaut extends StatelessWidget {
  const HalamanLaut({
    super.key,
    required this.tinggi,
    required this.kepala,
    required this.isi,
    this.cakrawala = .62,
  });

  /// Tinggi pemandangan, belum termasuk bilah status.
  final double tinggi;

  /// Isi di atas pemandangan.
  final Widget kepala;

  /// Isi di atas laut.
  final List<Widget> isi;
  final double cakrawala;

  @override
  Widget build(BuildContext context) {
    final atas = MediaQuery.paddingOf(context).top;
    return ColoredBox(
      color: context.warna.lautDalam,
      child: SingleChildScrollView(
        physics: const ClampingScrollPhysics(),
        child: Stack(
          children: [
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              height: tinggi + atas,
              child: Pemandangan(cakrawala: cakrawala),
            ),
            Padding(
              padding: EdgeInsets.only(top: atas),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: lebarIsi),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      ConstrainedBox(
                        constraints: BoxConstraints(minHeight: tinggi),
                        child: kepala,
                      ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 28),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: isi,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Judul halaman di langit, dengan tombol akun di kanan.
class KepalaLangit extends StatelessWidget {
  const KepalaLangit({super.key, required this.judul, required this.akun, this.sub});
  final String judul;
  final String? sub;
  final Akun akun;

  @override
  Widget build(BuildContext context) {
    final w = context.warna;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 16, 0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Semantics(
                  header: true,
                  child: Text(judul, style: slab.copyWith(fontSize: 26, color: w.diLangit)),
                ),
                if (sub != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(sub!,
                        style: TextStyle(
                            fontSize: 15, fontWeight: FontWeight.w600, color: w.diLangit)),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Tooltip(
            message: 'Akun dan tampilan',
            child: Material(
              color: w.kertas,
              shape: const CircleBorder(),
              elevation: 2,
              child: InkWell(
                customBorder: const CircleBorder(),
                onTap: () => bukaAkun(context, akun),
                child: SizedBox.square(
                  dimension: 48,
                  child: Center(
                    child: Text(akun.inisial,
                        textScaler: TextScaler.noScaling,
                        style: TextStyle(
                            fontSize: 16, fontWeight: FontWeight.w800, color: w.tinta)),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Judul bagian di atas laut.
class JudulLaut extends StatelessWidget {
  const JudulLaut(this.teks, {super.key, this.sub});
  final String teks;
  final String? sub;

  @override
  Widget build(BuildContext context) {
    final w = context.warna;
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 26, 4, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Semantics(
            header: true,
            child: Text(teks, style: slab.copyWith(fontSize: 20, color: w.diLaut)),
          ),
          if (sub != null)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(sub!, style: TextStyle(fontSize: 15, height: 1.4, color: w.diLautRedup)),
            ),
        ],
      ),
    );
  }
}

/// Dua belas lembar jatah cuti: yang terpakai tinggal sobekannya.
class DeretJatah extends StatelessWidget {
  const DeretJatah({super.key, required this.sisa, this.diLaut = false, this.akanDipakai = 0});
  final int sisa, akanDipakai;
  final bool diLaut;

  @override
  Widget build(BuildContext context) {
    final w = context.warna;
    return Semantics(
      label: 'Sisa $sisa dari $jatahCuti hari cuti',
      child: Row(
        children: [
          for (var i = 0; i < jatahCuti; i++)
            Expanded(
              child: Container(
                height: 30,
                margin: const EdgeInsets.symmetric(horizontal: 1.5),
                alignment: Alignment.topCenter,
                child: ClipPath(
                  clipper: _SobekBawah(i >= sisa),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 250),
                    height: i < sisa ? 30 : 13,
                    color: i >= sisa
                        ? (diLaut ? w.lautTengah : w.garis)
                        : i >= sisa - akanDipakai
                            ? Warna.siang.matahari
                            : w.malam
                                ? w.diLautRedup
                                : (diLaut ? w.kertas : w.lautTengah),
                    alignment: Alignment.topCenter,
                    child: Container(height: 5, color: i < sisa ? w.merahTua : null),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _SobekBawah extends CustomClipper<Path> {
  const _SobekBawah(this.sobek);
  final bool sobek;

  @override
  Path getClip(Size s) {
    if (!sobek) {
      return Path()
        ..addRRect(RRect.fromRectAndRadius(Offset.zero & s, const Radius.circular(2)));
    }
    return Path()
      ..lineTo(s.width, 0)
      ..lineTo(s.width, s.height * .7)
      ..lineTo(s.width * .75, s.height)
      ..lineTo(s.width * .5, s.height * .66)
      ..lineTo(s.width * .25, s.height * .95)
      ..lineTo(0, s.height * .6)
      ..close();
  }

  @override
  bool shouldReclip(_SobekBawah lama) => lama.sobek != sobek;
}

class Kosong extends StatelessWidget {
  const Kosong({super.key, required this.judul, required this.isi, this.tombol, this.onTombol});
  final String judul, isi;
  final String? tombol;
  final VoidCallback? onTombol;

  @override
  Widget build(BuildContext context) => Lembar(
        padding: const EdgeInsets.fromLTRB(24, 32, 24, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(judul, style: slab.copyWith(fontSize: 21, color: context.warna.tinta)),
            const SizedBox(height: 8),
            Text(isi),
            if (tombol != null) ...[
              const SizedBox(height: 18),
              FilledButton(onPressed: onTombol, child: Text(tombol!)),
            ],
          ],
        ),
      );
}

class PesanGalat extends StatelessWidget {
  const PesanGalat(this.pesan, {super.key});
  final String pesan;

  @override
  Widget build(BuildContext context) {
    final w = context.warna;
    return Semantics(
      liveRegion: true,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.error_outline_rounded, size: 20, color: w.merah),
          const SizedBox(width: 8),
          Expanded(
            child: Text(pesan, style: TextStyle(fontWeight: FontWeight.w600, color: w.merah)),
          ),
        ],
      ),
    );
  }
}

/// Tombol yang menampilkan putaran selama [onTekan] berjalan.
class TombolKerja extends StatefulWidget {
  const TombolKerja({super.key, required this.teks, required this.onTekan});
  final String teks;
  final Future<void> Function()? onTekan;

  @override
  State<TombolKerja> createState() => _TombolKerjaState();
}

class _TombolKerjaState extends State<TombolKerja> {
  bool _sibuk = false;

  @override
  Widget build(BuildContext context) => FilledButton(
        onPressed: widget.onTekan == null || _sibuk
            ? null
            : () async {
                setState(() => _sibuk = true);
                try {
                  await widget.onTekan!();
                } finally {
                  if (mounted) setState(() => _sibuk = false);
                }
              },
        child: _sibuk
            ? const SizedBox.square(
                dimension: 22, child: CircularProgressIndicator(strokeWidth: 2.6))
            : Text(widget.teks, textAlign: TextAlign.center),
      );
}

class HalamanMemuat extends StatelessWidget {
  const HalamanMemuat({super.key});

  @override
  Widget build(BuildContext context) => const Scaffold(
        body: Stack(
          fit: StackFit.expand,
          children: [
            Pemandangan(),
            Center(child: CircularProgressIndicator(semanticsLabel: 'Memuat')),
          ],
        ),
      );
}

class Tujuan {
  const Tujuan(this.nama, this.ikon, this.ikonAktif, {this.angka = 0});
  final String nama;
  final IconData ikon, ikonAktif;
  final int angka;
}

/// Kerangka halaman utama dengan bilah tujuan di bawah.
class Kerangka extends StatelessWidget {
  const Kerangka({
    super.key,
    required this.tujuan,
    required this.halaman,
    required this.aktif,
    required this.onPilih,
  });

  final List<Tujuan> tujuan;
  final List<Widget> halaman;
  final int aktif;
  final ValueChanged<int> onPilih;

  @override
  Widget build(BuildContext context) {
    final w = context.warna;
    return Scaffold(
      body: IndexedStack(
        index: aktif,
        sizing: StackFit.expand,
        children: [
          for (final (i, h) in halaman.indexed) TickerMode(enabled: i == aktif, child: h),
        ],
      ),
      bottomNavigationBar: Material(
        color: w.kertas,
        child: SafeArea(
          top: false,
          child: Align(
            heightFactor: 1,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: lebarIsi),
              child: Row(
                children: [
                  for (final (i, t) in tujuan.indexed) Expanded(child: _butir(context, i, t)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _butir(BuildContext context, int i, Tujuan t) {
    final w = context.warna;
    final ya = i == aktif;
    final warna = ya ? w.merah : w.tintaRedup;
    return Semantics(
      button: true,
      selected: ya,
      label: t.angka > 0 ? '${t.nama}, ${t.angka} menunggu' : t.nama,
      excludeSemantics: true,
      onTap: () => onPilih(i),
      child: InkWell(
        onTap: () => onPilih(i),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              height: 5,
              width: ya ? 44 : 0,
              color: w.merahTua,
            ),
            const SizedBox(height: 8),
            Badge(
              isLabelVisible: t.angka > 0,
              label: Text('${t.angka}'),
              backgroundColor: w.merahTua,
              textColor: Colors.white,
              child: Icon(ya ? t.ikonAktif : t.ikon, color: warna, size: 25),
            ),
            const SizedBox(height: 3),
            Text(t.nama,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textScaler: MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.2),
                style: TextStyle(
                    fontSize: 13,
                    fontWeight: ya ? FontWeight.w800 : FontWeight.w600,
                    color: warna)),
            const SizedBox(height: 9),
          ],
        ),
      ),
    );
  }
}

/// Lembar bawah berisi akun, tema, dan keluar.
Future<void> bukaAkun(BuildContext context, Akun akun) {
  final kendali = Kendali.of(context);
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    backgroundColor: context.warna.kertas,
    constraints: const BoxConstraints(maxWidth: lebarIsi),
    builder: (lembar) => ListenableBuilder(
      listenable: kendali,
      builder: (lembar, _) {
        final w = lembar.warna;
        final lain = akun.peran == Peran.hrd ? Peran.karyawan : Peran.hrd;
        return ColoredBox(
          color: w.kertas,
          child: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(akun.nama, style: slab.copyWith(fontSize: 22, color: w.tinta)),
                  const SizedBox(height: 4),
                  Text('${akun.email}, ${akun.peran.kode}',
                      style: TextStyle(color: w.tintaRedup)),
                  const SizedBox(height: 20),
                  const Text('Tampilan', style: TextStyle(fontWeight: FontWeight.w800)),
                  const SizedBox(height: 8),
                  SegmentedButton<Suasana>(
                    showSelectedIcon: false,
                    segments: const [
                      ButtonSegment(value: Suasana.siang, label: Text('Siang')),
                      ButtonSegment(value: Suasana.malam, label: Text('Malam')),
                      ButtonSegment(value: Suasana.ikutJam, label: Text('Ikut jam')),
                    ],
                    selected: {kendali.suasana},
                    onSelectionChanged: (s) => kendali.aturSuasana(s.first),
                  ),
                  const SizedBox(height: 20),
                  if (kendali.layanan.simulasi) ...[
                    FilledButton(
                      onPressed: () {
                        Navigator.pop(lembar);
                        kendali.mulaiSimulasi(lain);
                      },
                      child: Text('Lihat sebagai ${lain.kode}'),
                    ),
                    const SizedBox(height: 10),
                  ],
                  OutlinedButton(
                    onPressed: () async {
                      Navigator.pop(lembar);
                      try {
                        await kendali.keluar();
                      } on GalatCuti catch (e) {
                        if (context.mounted) beriTahu(context, e.pesan);
                      }
                    },
                    child: const Text('Keluar'),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    ),
  );
}
