import 'package:flutter/material.dart';

import '../data/akun.dart';
import '../data/layanan.dart';
import '../data/tanggal.dart';
import '../kendali.dart';
import '../tampilan/kisi_kalender.dart';
import '../tampilan/komponen.dart';
import '../tampilan/lembar.dart';
import '../tampilan/pesawat.dart';
import '../tampilan/tema.dart';
import 'masuk.dart' show Isian;

/// Rentang hari yang sedang dipilih di halaman pengajuan.
class PilihanHari extends ChangeNotifier {
  DateTime? mulai, selesai;
  DateTime bulan = DateTime(hariIni().year, hariIni().month);

  int get lama => mulai == null ? 0 : selisihHari(mulai!, selesai!) + 1;

  void atur(DateTime a, DateTime b) {
    mulai = a;
    selesai = b;
    bulan = DateTime(a.year, a.month);
    notifyListeners();
  }

  /// Ketukan pertama memilih satu hari, ketukan kedua memanjangkannya.
  void ketuk(DateTime d) {
    final a = mulai;
    if (a != null && a == selesai && d.isAfter(a)) {
      selesai = d;
    } else if (a == d && selesai == d) {
      mulai = selesai = null;
    } else {
      mulai = selesai = d;
    }
    notifyListeners();
  }

  void gantiBulan(DateTime b) {
    bulan = b;
    notifyListeners();
  }

  void kosongkan() {
    mulai = selesai = null;
    notifyListeners();
  }
}

class HalamanAjukan extends StatefulWidget {
  const HalamanAjukan({
    super.key,
    required this.akun,
    required this.pilihan,
    required this.onTerkirim,
  });

  final Akun akun;
  final PilihanHari pilihan;
  final VoidCallback onTerkirim;

  @override
  State<HalamanAjukan> createState() => _HalamanAjukanState();
}

class _HalamanAjukanState extends State<HalamanAjukan> {
  final _keterangan = TextEditingController();
  String? _galat;
  bool _mengirim = false;

  @override
  void dispose() {
    _keterangan.dispose();
    super.dispose();
  }

  Future<void> _kirim() async {
    final p = widget.pilihan;
    setState(() {
      _galat = null;
      _mengirim = true;
    });
    try {
      await Kendali.of(context)
          .layanan
          .ajukan(widget.akun, p.mulai!, p.selesai!, _keterangan.text.trim());
      if (!mounted) return;
      FocusScope.of(context).unfocus();
      await terbangkanPengajuan(context);
      if (!mounted) return;
      _keterangan.clear();
      p.kosongkan();
      widget.onTerkirim();
    } on GalatCuti catch (e) {
      if (mounted) setState(() => _galat = e.pesan);
    } finally {
      if (mounted) setState(() => _mengirim = false);
    }
  }

  String? _larangan(int lama) {
    if (lama > jatahCuti) return 'Sekali cuti paling lama $jatahCuti hari. Kurangi pilihanmu.';
    if (lama > widget.akun.sisaCuti) {
      return 'Kamu memilih $lama hari, sisa cutimu ${widget.akun.sisaCuti} hari.';
    }
    return null;
  }

  /// Aplikasi menyimpan satu pengajuan per orang, jadi yang lama tertimpa.
  String? _peringatan() {
    final a = widget.akun;
    if (!a.adaPengajuan || _mengirim) return null;
    final kapan = rentang(a.mulai!, a.selesai!);
    if (a.status == StatusCuti.menunggu) {
      return 'Pengajuan $kapan masih menunggu dan akan diganti dengan yang ini.';
    }
    if (a.status == StatusCuti.disetujui && !a.selesai!.isBefore(hariIni())) {
      return 'Cuti $kapan yang sudah disetujui tidak akan tampil lagi setelah kamu mengirim '
          'pengajuan baru. Jatahnya tetap terpotong.';
    }
    return null;
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: widget.pilihan,
        builder: (context, _) {
          final w = context.warna;
          final p = widget.pilihan;
          final lama = p.lama;
          final larangan = _larangan(lama);
          final peringatan = _peringatan();
          final libur = Kendali.of(context).libur;

          return HalamanLaut(
            tinggi: 170,
            kepala: KepalaLangit(
              judul: 'Ajukan cuti',
              sub: 'Ketuk hari pertama, lalu hari terakhir.',
              akun: widget.akun,
            ),
            isi: [
              Lembar(
                padding: const EdgeInsets.fromLTRB(14, 18, 14, 14),
                child: KisiKalender(
                  bulan: p.bulan,
                  libur: libur,
                  mulai: p.mulai,
                  selesai: p.selesai,
                  onBulan: p.gantiBulan,
                  onTanggal: (d) {
                    setState(() => _galat = null);
                    p.ketuk(d);
                  },
                ),
              ),
              const SizedBox(height: 14),
              Lembar(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      lama == 0
                          ? 'Belum ada hari yang dipilih'
                          : '$lama hari, ${rentang(p.mulai!, p.selesai!)}',
                      style: slab.copyWith(fontSize: 19, color: w.tinta),
                    ),
                    if (lama > 0 && lama <= jatahCuti) ...[
                      const SizedBox(height: 14),
                      TumpukanHari(mulai: p.mulai!, lama: lama),
                    ],
                    const SizedBox(height: 16),
                    DeretJatah(
                      sisa: widget.akun.sisaCuti,
                      akanDipakai: lama.clamp(0, widget.akun.sisaCuti),
                    ),
                    const SizedBox(height: 6),
                    if (larangan != null)
                      PesanGalat(larangan)
                    else
                      Text(
                        lama == 0
                            ? 'Sisa cutimu ${widget.akun.sisaCuti} hari'
                            : 'Sisa ${widget.akun.sisaCuti - lama} hari kalau disetujui. '
                                'Akhir pekan ikut dihitung.',
                        style: TextStyle(color: w.tintaRedup),
                      ),
                    Isian(
                      label: 'Keterangan',
                      contoh: 'Contoh: pulang kampung ke Solo',
                      kendali: _keterangan,
                      baris: 2,
                      maks: 120,
                    ),
                    if (peringatan != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(Icons.info_outline_rounded, size: 20, color: w.tintaRedup),
                            const SizedBox(width: 8),
                            Expanded(child: Text(peringatan)),
                          ],
                        ),
                      ),
                    if (_galat != null)
                      Padding(padding: const EdgeInsets.only(top: 12), child: PesanGalat(_galat!)),
                    const SizedBox(height: 16),
                    TombolKerja(
                      teks: lama == 0 ? 'Pilih hari dulu' : 'Ajukan cuti $lama hari',
                      onTekan: lama == 0 || larangan != null ? null : _kirim,
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      );
}

/// Lembar hari yang dipilih, bertumpuk seperti kipas kalau banyak.
class TumpukanHari extends StatelessWidget {
  const TumpukanHari({super.key, required this.mulai, required this.lama});
  final DateTime mulai;
  final int lama;

  @override
  Widget build(BuildContext context) {
    const lebar = 54.0;
    final libur = Kendali.of(context).libur;
    return SizedBox(
      height: lebar * 1.24 + 8,
      child: LayoutBuilder(
        builder: (context, k) {
          final langkah =
              lama == 1 ? 0.0 : ((k.maxWidth - lebar - 6) / (lama - 1)).clamp(0.0, lebar + 6);
          return Stack(
            clipBehavior: Clip.none,
            children: [
              for (var i = 0; i < lama; i++)
                AnimatedPositioned(
                  key: ValueKey(tambahHari(mulai, i)),
                  duration: Duration(milliseconds: context.tanpaGerak ? 0 : 260),
                  curve: Curves.easeOutCubic,
                  left: i * langkah,
                  top: 4,
                  child: Transform.rotate(
                    angle: langkah < lebar ? (i.isEven ? -.035 : .03) : 0,
                    child: LembarMini(
                      tambahHari(mulai, i),
                      lebar: lebar,
                      merah: libur.tanggalMerah(tambahHari(mulai, i)),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}
