import 'package:flutter/material.dart';

import '../data/akun.dart';
import '../data/tanggal.dart';
import '../kendali.dart';
import '../tampilan/kisi_kalender.dart';
import '../tampilan/komponen.dart';
import '../tampilan/lembar.dart';
import '../tampilan/tema.dart';

/// Hari libur nasional dan siapa yang cuti. Dipakai karyawan dan HRD.
class HalamanKalender extends StatefulWidget {
  const HalamanKalender({super.key, required this.akun, required this.orang});
  final Akun akun;
  final List<Akun> orang;

  @override
  State<HalamanKalender> createState() => _HalamanKalenderState();
}

class _HalamanKalenderState extends State<HalamanKalender> {
  var _hari = hariIni();
  late var _bulan = DateTime(_hari.year, _hari.month);

  @override
  Widget build(BuildContext context) {
    final w = context.warna;
    final libur = Kendali.of(context).libur;
    final info = libur.pada(_hari);
    final cuti = widget.orang.where((a) => a.cutiPada(_hari)).toList();
    final daftar = libur.bulan(_bulan);
    final hrd = widget.akun.peran == Peran.hrd;

    return HalamanLaut(
      tinggi: 170,
      kepala: KepalaLangit(
        judul: 'Kalender',
        sub: hrd ? 'Hari libur dan karyawan yang cuti.' : 'Hari libur dan cutimu.',
        akun: widget.akun,
      ),
      isi: [
        Lembar(
          padding: const EdgeInsets.fromLTRB(14, 18, 14, 14),
          child: KisiKalender(
            bulan: _bulan,
            libur: libur,
            mulai: _hari,
            selesai: _hari,
            titik: (d) => widget.orang.where((a) => a.cutiPada(d)).length,
            onBulan: (b) => setState(() => _bulan = b),
            onTanggal: (d) => setState(() => _hari = d),
          ),
        ),
        const SizedBox(height: 14),
        Lembar(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(tanggalLengkap(_hari), style: slab.copyWith(fontSize: 19, color: w.tinta)),
              const SizedBox(height: 6),
              if (info != null)
                Text(info.nama,
                    style: TextStyle(fontWeight: FontWeight.w800, color: w.merah)),
              if (hrd)
                for (final a in cuti)
                  Text('${a.nama} cuti, ${rentang(a.mulai!, a.selesai!)}')
              else if (cuti.isNotEmpty)
                const Text('Kamu cuti di hari ini.'),
              if (cuti.isEmpty && (hrd || info == null))
                Text(hrd ? 'Tidak ada karyawan yang cuti.' : 'Tidak ada libur atau cuti.',
                    style: TextStyle(color: w.tintaRedup)),
            ],
          ),
        ),
        JudulLaut('Libur ${namaBulan[_bulan.month - 1]}',
            sub: daftar.isEmpty ? 'Tidak ada libur nasional di bulan ini.' : null),
        for (final e in daftar)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Row(
              children: [
                LembarMini(e.key, merah: !e.value.cutiBersama),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(e.value.nama,
                      style: TextStyle(
                          fontSize: 16, fontWeight: FontWeight.w600, color: w.diLaut)),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
