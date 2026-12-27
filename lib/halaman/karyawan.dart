import 'package:flutter/material.dart';

import '../data/akun.dart';
import '../data/tanggal.dart';
import '../kendali.dart';
import '../tampilan/kalender_sobek.dart';
import '../tampilan/komponen.dart';
import '../tampilan/lembar.dart';
import '../tampilan/stempel.dart';
import '../tampilan/tema.dart';
import 'ajukan.dart';
import 'kalender.dart';
import 'status.dart';

class BerandaKaryawan extends StatefulWidget {
  const BerandaKaryawan({super.key, required this.akun});
  final Akun akun;

  @override
  State<BerandaKaryawan> createState() => _BerandaKaryawanState();
}

class _BerandaKaryawanState extends State<BerandaKaryawan> {
  int _aktif = 0;
  final _pilihan = PilihanHari();

  @override
  void dispose() {
    _pilihan.dispose();
    super.dispose();
  }

  void _ke(int i) => setState(() => _aktif = i);

  void _ajukan([DateTime? mulai, DateTime? selesai]) {
    if (mulai != null) _pilihan.atur(mulai, selesai ?? mulai);
    _ke(1);
  }

  @override
  Widget build(BuildContext context) => Kerangka(
        aktif: _aktif,
        onPilih: _ke,
        tujuan: const [
          Tujuan('Beranda', Icons.home_outlined, Icons.home_rounded),
          Tujuan('Ajukan', Icons.edit_calendar_outlined, Icons.edit_calendar_rounded),
          Tujuan('Kalender', Icons.calendar_month_outlined, Icons.calendar_month_rounded),
          Tujuan('Status', Icons.approval_outlined, Icons.approval_rounded),
        ],
        halaman: [
          _Beranda(akun: widget.akun, onAjukan: _ajukan, onStatus: () => _ke(3)),
          HalamanAjukan(akun: widget.akun, pilihan: _pilihan, onTerkirim: () => _ke(3)),
          HalamanKalender(akun: widget.akun, orang: [widget.akun]),
          HalamanStatus(akun: widget.akun, onAjukan: _ajukan),
        ],
      );
}

String _salam() => switch (DateTime.now().hour) {
      < 4 => 'Selamat malam',
      < 11 => 'Selamat pagi',
      < 15 => 'Selamat siang',
      < 18 => 'Selamat sore',
      _ => 'Selamat malam',
    };

class _Beranda extends StatelessWidget {
  const _Beranda({required this.akun, required this.onAjukan, required this.onStatus});
  final Akun akun;
  final void Function([DateTime?, DateTime?]) onAjukan;
  final VoidCallback onStatus;

  @override
  Widget build(BuildContext context) {
    final w = context.warna;
    final kejepit = Kendali.of(context)
        .libur
        .hariKejepit(hariIni())
        .where((h) => h.cuti <= akun.sisaCuti && h.libur >= 4)
        .take(3)
        .toList();
    final sisa = MukaKalender(
      pita: 'Sisa cuti',
      angka: '${akun.sisaCuti}',
      judul: akun.sisaCuti == 0 ? 'Jatahmu habis' : 'hari lagi',
      catatan: akun.sisaCuti == 0 ? '' : 'Sobek untuk mengajukan',
      merah: akun.sisaCuti == 0,
    );

    return HalamanLaut(
      tinggi: 400,
      kepala: Column(
        children: [
          KepalaLangit(
            judul: '${_salam()}, ${akun.namaDepan}',
            sub: tanggalLengkap(hariIni()),
            akun: akun,
          ),
          const SizedBox(height: 18),
          KalenderSobek(
            label: 'Sisa cuti ${akun.sisaCuti} hari. Ajukan cuti',
            depan: sisa,
            belakang: sisa,
            tumpukan: akun.sisaCuti - 1,
            onSobek: onAjukan,
          ),
          const SizedBox(height: 22),
        ],
      ),
      isi: [
        DeretJatah(sisa: akun.sisaCuti, diLaut: true),
        const SizedBox(height: 8),
        Text(
          '${jatahCuti - akun.sisaCuti} dari $jatahCuti hari sudah terpakai',
          style: TextStyle(color: w.diLautRedup),
        ),
        if (akun.adaPengajuan) ...[
          const JudulLaut('Pengajuan terakhir'),
          Lembar(
            onTap: onStatus,
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(rentang(akun.mulai!, akun.selesai!),
                          style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
                      const SizedBox(height: 2),
                      Text(
                        akun.keterangan.isEmpty ? '${akun.lama} hari' : akun.keterangan,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(color: w.tintaRedup),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Stempel(akun.status, ukuran: 16, selesai: akun.selesai!.isBefore(hariIni())),
              ],
            ),
          ),
        ],
        if (kejepit.isNotEmpty) ...[
          const JudulLaut('Hari kejepit',
              sub: 'Cuti sebentar di antara hari libur, liburnya jadi panjang.'),
          for (final h in kejepit)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Lembar(
                padding: const EdgeInsets.fromLTRB(16, 20, 16, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Cuti ${h.cuti} hari, libur ${h.libur} hari',
                        style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 5,
                      runSpacing: 5,
                      children: [
                        for (var i = 0; i < h.libur; i++)
                          Builder(builder: (context) {
                            final d = tambahHari(h.liburMulai, i);
                            final cuti = !d.isBefore(h.mulai) && !d.isAfter(h.selesai);
                            return cuti
                                ? Theme(
                                    data: buatTema(Warna.siang),
                                    child: LembarMini(d,
                                        lebar: 42,
                                        pita: const Color(0xFFD98E0B),
                                        latar: Warna.siang.matahari),
                                  )
                                : LembarMini(d, lebar: 42, merah: true);
                          }),
                      ],
                    ),
                    const SizedBox(height: 4),
                    TextButton(
                      style: TextButton.styleFrom(
                          padding: EdgeInsets.zero, foregroundColor: w.merah),
                      onPressed: () => onAjukan(h.mulai, h.selesai),
                      child: Text('Ajukan cuti ${rentang(h.mulai, h.selesai)}'),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ],
    );
  }
}
