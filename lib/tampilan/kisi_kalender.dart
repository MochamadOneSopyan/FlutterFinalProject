import 'package:flutter/material.dart';

import '../data/libur.dart';
import '../data/tanggal.dart';
import 'tema.dart';

/// Kalender sebulan. Dipakai untuk memilih hari cuti dan melihat hari libur.
class KisiKalender extends StatelessWidget {
  const KisiKalender({
    super.key,
    required this.bulan,
    required this.libur,
    required this.onBulan,
    required this.onTanggal,
    this.mulai,
    this.selesai,
    this.titik,
  });

  final DateTime bulan;
  final KalenderLibur libur;
  final ValueChanged<DateTime> onBulan;
  final ValueChanged<DateTime> onTanggal;
  final DateTime? mulai, selesai;

  /// Jumlah orang yang cuti pada suatu tanggal.
  final int Function(DateTime)? titik;

  @override
  Widget build(BuildContext context) {
    final w = context.warna;
    final awal = DateTime(bulan.year, bulan.month);
    final geser = awal.weekday % 7; // Minggu di kolom pertama.
    final jumlah = DateTime(bulan.year, bulan.month + 1, 0).day;
    final baris = ((geser + jumlah) / 7).ceil();

    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: Text('${namaBulan[bulan.month - 1]} ${bulan.year}',
                  style: slab.copyWith(fontSize: 21, color: w.tinta)),
            ),
            IconButton(
              tooltip: 'Bulan sebelumnya',
              onPressed: () => onBulan(DateTime(bulan.year, bulan.month - 1)),
              icon: const Icon(Icons.chevron_left_rounded),
            ),
            IconButton(
              tooltip: 'Bulan berikutnya',
              onPressed: () => onBulan(DateTime(bulan.year, bulan.month + 1)),
              icon: const Icon(Icons.chevron_right_rounded),
            ),
          ],
        ),
        const SizedBox(height: 6),
        ExcludeSemantics(
          child: Row(
            children: [
              for (final h in const ['Min', 'Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab'])
                Expanded(
                  child: Text(h,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: h == 'Min' ? w.merah : w.tintaRedup)),
                ),
            ],
          ),
        ),
        const SizedBox(height: 4),
        for (var b = 0; b < baris; b++)
          Row(
            children: [
              for (var k = 0; k < 7; k++)
                Expanded(child: _kotak(context, b * 7 + k - geser + 1, jumlah)),
            ],
          ),
      ],
    );
  }

  Widget _kotak(BuildContext context, int hari, int jumlah) {
    if (hari < 1 || hari > jumlah) return const SizedBox(height: 46);
    final w = context.warna;
    final d = DateTime(bulan.year, bulan.month, hari);
    final info = libur.pada(d);
    final merah = libur.tanggalMerah(d);
    final a = mulai, z = selesai;
    final dipilih = a != null && z != null && !d.isBefore(a) && !d.isAfter(z);
    final ujungKiri = dipilih && (d == a || d.weekday == DateTime.sunday || hari == 1);
    final ujungKanan = dipilih && (d == z || d.weekday == DateTime.saturday || hari == jumlah);
    final kini = d == hariIni();
    final orang = titik?.call(d) ?? 0;

    return Semantics(
      button: true,
      selected: dipilih,
      label: [
        tanggalLengkap(d),
        if (kini) 'hari ini',
        if (info != null) info.nama,
        if (orang > 0) '$orang orang cuti',
      ].join(', '),
      excludeSemantics: true,
      onTap: () => onTanggal(d),
      child: InkWell(
        key: ValueKey('tgl-${d.year}-${d.month}-${d.day}'),
        borderRadius: BorderRadius.circular(8),
        onTap: () => onTanggal(d),
        child: SizedBox(
          height: 46,
          child: Stack(
            alignment: Alignment.center,
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 160),
                margin: EdgeInsets.fromLTRB(ujungKiri ? 3 : 0, 3, ujungKanan ? 3 : 0, 3),
                decoration: BoxDecoration(
                  color: dipilih ? Warna.siang.matahari : Warna.siang.matahari.withValues(alpha: 0),
                  borderRadius: BorderRadius.horizontal(
                    left: Radius.circular(ujungKiri ? 8 : 0),
                    right: Radius.circular(ujungKanan ? 8 : 0),
                  ),
                ),
              ),
              if (kini)
                Container(
                  margin: const EdgeInsets.all(5),
                  decoration: BoxDecoration(
                    border: Border.all(color: dipilih ? Warna.siang.tinta : w.tinta, width: 1.6),
                    borderRadius: BorderRadius.circular(7),
                  ),
                ),
              Text(
                '$hari',
                textScaler: MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.4),
                style: slab.copyWith(
                  fontSize: 17,
                  color: dipilih
                      ? (merah ? Warna.siang.merahTua : Warna.siang.tinta)
                      : (merah ? w.merah : w.tinta),
                ),
              ),
              if (orang > 0 || info?.cutiBersama == true)
                Positioned(
                  bottom: 6,
                  child: Row(
                    children: [
                      for (var i = 0; i < orang.clamp(0, 3); i++) _bulat(w.hijau),
                      if (info?.cutiBersama == true)
                        _bulat(dipilih ? Warna.siang.merahTua : w.merah),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _bulat(Color c) => Container(
        width: 5,
        height: 5,
        margin: const EdgeInsets.symmetric(horizontal: 1),
        decoration: BoxDecoration(color: c, shape: BoxShape.circle),
      );
}
