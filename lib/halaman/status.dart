import 'package:flutter/material.dart';

import '../data/akun.dart';
import '../data/tanggal.dart';
import '../tampilan/komponen.dart';
import '../tampilan/lembar.dart';
import '../tampilan/stempel.dart';
import '../tampilan/tema.dart';
import 'ajukan.dart' show TumpukanHari;

class HalamanStatus extends StatelessWidget {
  const HalamanStatus({super.key, required this.akun, required this.onAjukan});
  final Akun akun;
  final VoidCallback onAjukan;

  @override
  Widget build(BuildContext context) => HalamanLaut(
        tinggi: 200,
        kepala: KepalaLangit(judul: 'Status cuti', sub: _ringkas(), akun: akun),
        isi: [
          if (!akun.adaPengajuan)
            Kosong(
              judul: 'Belum ada pengajuan',
              isi: 'Pilih harinya, tulis alasannya, lalu tunggu cap dari HRD.',
              tombol: 'Ajukan cuti',
              onTombol: onAjukan,
            )
          else
            _lembar(context),
        ],
      );

  String _ringkas() {
    if (!akun.adaPengajuan) return 'Sisa cutimu ${akun.sisaCuti} hari.';
    final kini = hariIni();
    switch (akun.status) {
      case StatusCuti.menunggu:
        return 'HRD belum menjawab.';
      case StatusCuti.ditolak:
        return 'Jatah cutimu tidak terpotong.';
      default:
        if (akun.selesai!.isBefore(kini)) return 'Cutimu sudah selesai.';
        if (akun.cutiPada(kini)) return 'Kamu sedang cuti. Selamat berlibur!';
        return '${selisihHari(kini, akun.mulai!)} hari lagi berangkat.';
    }
  }

  Widget _lembar(BuildContext context) {
    final w = context.warna;
    final selesai = akun.selesai!.isBefore(hariIni());
    return Lembar(
      padding: const EdgeInsets.fromLTRB(20, 28, 20, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(rentang(akun.mulai!, akun.selesai!),
              style: slab.copyWith(fontSize: 23, color: w.tinta)),
          const SizedBox(height: 4),
          Text(akun.keterangan.isEmpty ? 'Tanpa keterangan' : akun.keterangan,
              style: TextStyle(fontSize: 16, color: w.tintaRedup)),
          const SizedBox(height: 18),
          TumpukanHari(mulai: akun.mulai!, lama: akun.lama),
          const SizedBox(height: 30),
          Center(
            child: Semantics(
              label: 'Status ${Stempel.teks(akun.status, selesai: selesai)}',
              excludeSemantics: true,
              child: HantamStempel(
                key: ValueKey(akun.status),
                child: Stempel(akun.status, ukuran: 38, selesai: selesai),
              ),
            ),
          ),
          const SizedBox(height: 32),
          _baris(w, 'Lama cuti', '${akun.lama} hari'),
          _baris(w, 'Sisa cuti sekarang', '${akun.sisaCuti} hari'),
          if (akun.status == StatusCuti.menunggu)
            _baris(w, 'Sisa kalau disetujui', '${akun.sisaCuti - akun.lama} hari'),
          const SizedBox(height: 18),
          OutlinedButton(
            onPressed: onAjukan,
            child: Text(akun.status == StatusCuti.menunggu ? 'Ganti pengajuan' : 'Ajukan lagi'),
          ),
        ],
      ),
    );
  }

  Widget _baris(Warna w, String a, String b) => Container(
        padding: const EdgeInsets.symmetric(vertical: 11),
        decoration: BoxDecoration(border: Border(top: BorderSide(color: w.garis))),
        child: Row(
          children: [
            Expanded(child: Text(a, style: TextStyle(color: w.tintaRedup))),
            Text(b, style: const TextStyle(fontWeight: FontWeight.w800)),
          ],
        ),
      );
}
