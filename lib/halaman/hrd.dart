import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/akun.dart';
import '../data/layanan.dart';
import '../data/tanggal.dart';
import '../kendali.dart';
import '../tampilan/komponen.dart';
import '../tampilan/lembar.dart';
import '../tampilan/stempel.dart';
import '../tampilan/tema.dart';
import 'ajukan.dart' show TumpukanHari;
import 'kalender.dart';
import 'masuk.dart' show Isian;

class BerandaHrd extends StatefulWidget {
  const BerandaHrd({super.key, required this.akun});
  final Akun akun;

  @override
  State<BerandaHrd> createState() => _BerandaHrdState();
}

class _BerandaHrdState extends State<BerandaHrd> {
  int _aktif = 0;
  Stream<List<Akun>>? _karyawan;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _karyawan ??= Kendali.of(context).layanan.semuaKaryawan();
  }

  @override
  Widget build(BuildContext context) => StreamBuilder<List<Akun>>(
        stream: _karyawan,
        builder: (context, s) {
          final orang = s.data ?? const <Akun>[];
          final menunggu = orang.where((a) => a.status == StatusCuti.menunggu).toList()
            ..sort((a, b) => a.mulai!.compareTo(b.mulai!));
          return Kerangka(
            aktif: _aktif,
            onPilih: (i) => setState(() => _aktif = i),
            tujuan: [
              Tujuan('Permintaan', Icons.approval_outlined, Icons.approval_rounded,
                  angka: menunggu.length),
              const Tujuan('Karyawan', Icons.groups_outlined, Icons.groups_rounded),
              const Tujuan('Kalender', Icons.calendar_month_outlined, Icons.calendar_month_rounded),
            ],
            halaman: [
              _Permintaan(
                akun: widget.akun,
                menunggu: menunggu,
                orang: orang,
                memuat: !s.hasData && !s.hasError,
                gagal: s.hasError,
              ),
              _DaftarKaryawan(akun: widget.akun, orang: orang),
              HalamanKalender(akun: widget.akun, orang: orang),
            ],
          );
        },
      );
}

class _Permintaan extends StatefulWidget {
  const _Permintaan({
    required this.akun,
    required this.menunggu,
    required this.orang,
    required this.memuat,
    required this.gagal,
  });

  final Akun akun;
  final List<Akun> menunggu, orang;
  final bool memuat, gagal;

  @override
  State<_Permintaan> createState() => _PermintaanState();
}

class _PermintaanState extends State<_Permintaan> with SingleTickerProviderStateMixin {
  late final _pergi =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 420));

  /// Urutan yang dilewati HRD, dipindah ke belakang tumpukan.
  final _dilewati = <String>[];

  /// Pengajuan yang baru dicap, ditahan di layar sampai animasinya selesai.
  Akun? _dicap;
  StatusCuti? _cap;
  bool _sibuk = false;
  String? _galat;

  @override
  void dispose() {
    _pergi.dispose();
    super.dispose();
  }

  List<Akun> get _antrean {
    int urut(Akun a) => _dilewati.indexOf(a.id);
    return [
      ...widget.menunggu.where((a) => urut(a) < 0),
      ...widget.menunggu.where((a) => urut(a) >= 0).toList()
        ..sort((a, b) => urut(a).compareTo(urut(b))),
    ];
  }

  Future<void> _putuskan(Akun a, StatusCuti cap) async {
    final layanan = Kendali.of(context).layanan;
    final diam = context.tanpaGerak;
    setState(() {
      _sibuk = true;
      _galat = null;
      _dicap = a;
    });
    try {
      await (cap == StatusCuti.disetujui ? layanan.setujui(a) : layanan.tolak(a));
      if (!mounted) return;
      setState(() => _cap = cap);
      HapticFeedback.heavyImpact();
      if (!diam) {
        await Future<void>.delayed(const Duration(milliseconds: 950));
        if (!mounted) return;
        await _pergi.forward(from: 0);
      }
      if (!mounted) return;
      beriTahu(
        context,
        cap == StatusCuti.disetujui
            ? 'Cuti ${a.namaDepan} disetujui'
            : 'Cuti ${a.namaDepan} ditolak',
      );
    } on GalatCuti catch (e) {
      if (mounted) setState(() => _galat = e.pesan);
    } finally {
      if (mounted) {
        setState(() {
          _sibuk = false;
          _dicap = null;
          _cap = null;
        });
        _pergi.value = 0;
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final kini = hariIni();
    final cuti = widget.orang.where((a) => a.cutiPada(kini)).length;
    final antrean = _antrean;
    final depan = _dicap ?? antrean.firstOrNull;
    final sisanya = antrean.where((a) => a.id != depan?.id).length;

    return HalamanLaut(
      tinggi: 210,
      kepala: KepalaLangit(
        judul: 'Halo, ${widget.akun.namaDepan}',
        sub: widget.gagal || widget.memuat
            ? null
            : '${widget.menunggu.length} permintaan menunggu, $cuti orang cuti hari ini.',
        akun: widget.akun,
      ),
      isi: [
        if (widget.gagal)
          const Kosong(
            judul: 'Data karyawan tidak bisa dibuka',
            isi: 'Periksa internetmu, atau pastikan akun ini punya izin HRD di Firestore.',
          )
        else if (widget.memuat)
          const Center(child: CircularProgressIndicator(semanticsLabel: 'Memuat'))
        else if (depan == null)
          const Kosong(
            judul: 'Semua sudah dijawab',
            isi: 'Permintaan cuti baru akan muncul di sini.',
          )
        else ...[
          Stack(
            clipBehavior: Clip.none,
            children: [
              for (var i = sisanya.clamp(0, 2); i > 0; i--)
                Positioned.fill(
                  child: Transform.translate(
                    offset: Offset(0, i * 9),
                    child: Transform.rotate(
                      angle: i.isOdd ? .018 : -.014,
                      child: Lembar(warna: context.warna.kertasRedup, child: const SizedBox()),
                    ),
                  ),
                ),
              AnimatedBuilder(
                animation: _pergi,
                builder: (context, anak) {
                  final t = Curves.easeInCubic.transform(_pergi.value);
                  final arah = _cap == StatusCuti.ditolak ? -1 : 1;
                  return Transform.translate(
                    offset: Offset(arah * t * (MediaQuery.sizeOf(context).width + 80), -40 * t),
                    child: Transform.rotate(angle: arah * t * .3, child: anak),
                  );
                },
                child: _lembar(context, depan),
              ),
            ],
          ),
          if (sisanya > 0) ...[
            const SizedBox(height: 28),
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text('$sisanya permintaan lagi di bawahnya',
                    style: TextStyle(color: context.warna.diLautRedup)),
                TextButton(
                  style: TextButton.styleFrom(
                      padding: EdgeInsets.zero,
                      foregroundColor: context.warna.diLaut,
                      disabledForegroundColor: context.warna.diLautRedup),
                  onPressed: _sibuk
                      ? null
                      : () => setState(() {
                            _galat = null;
                            _dilewati
                              ..remove(depan.id)
                              ..add(depan.id);
                          }),
                  child: const Text('Lihat berikutnya'),
                ),
              ],
            ),
          ],
        ],
      ],
    );
  }

  Widget _lembar(BuildContext context, Akun a) {
    final w = context.warna;
    // Rekan yang cutinya bersinggungan membantu HRD menimbang.
    final bentrok = widget.orang.where((o) =>
        o.id != a.id &&
        o.status == StatusCuti.disetujui &&
        o.adaPengajuan &&
        !o.selesai!.isBefore(a.mulai!) &&
        !o.mulai!.isAfter(a.selesai!));

    return Lembar(
      key: ValueKey(a.id),
      padding: const EdgeInsets.fromLTRB(20, 26, 20, 20),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(a.nama, style: slab.copyWith(fontSize: 23, color: w.tinta)),
              Text(a.email, style: TextStyle(color: w.tintaRedup)),
              const SizedBox(height: 18),
              TumpukanHari(mulai: a.mulai!, lama: a.lama),
              const SizedBox(height: 12),
              Text('${a.lama} hari, ${rentang(a.mulai!, a.selesai!)}',
                  style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
              const SizedBox(height: 4),
              Text(a.keterangan.isEmpty ? 'Tanpa keterangan' : a.keterangan,
                  style: const TextStyle(fontSize: 16)),
              const SizedBox(height: 18),
              DeretJatah(sisa: a.sisaCuti, akanDipakai: a.lama.clamp(0, a.sisaCuti)),
              const SizedBox(height: 6),
              if (a.sisaCukup)
                Text('Sisa ${a.sisaCuti} hari, jadi ${a.sisaCuti - a.lama} kalau disetujui',
                    style: TextStyle(color: w.tintaRedup))
              else
                PesanGalat('Sisa cutinya tinggal ${a.sisaCuti} hari, tidak cukup.'),
              const SizedBox(height: 4),
              Text(
                bentrok.isEmpty
                    ? 'Tidak ada karyawan lain yang cuti di hari itu.'
                    : 'Di hari itu ${bentrok.map((o) => o.namaDepan).join(', ')} juga cuti.',
                style: TextStyle(color: w.tintaRedup),
              ),
              if (_galat != null)
                Padding(padding: const EdgeInsets.only(top: 12), child: PesanGalat(_galat!)),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: _sibuk ? null : () => _putuskan(a, StatusCuti.ditolak),
                      child: const Text('Tolak'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: Warna.siang.hijau,
                        foregroundColor: Colors.white,
                      ),
                      onPressed: _sibuk || !a.sisaCukup
                          ? null
                          : () => _putuskan(a, StatusCuti.disetujui),
                      child: const Text('Setujui'),
                    ),
                  ),
                ],
              ),
            ],
          ),
          if (_cap != null) HantamStempel(child: Stempel(_cap!, ukuran: 44)),
        ],
      ),
    );
  }
}

class _DaftarKaryawan extends StatefulWidget {
  const _DaftarKaryawan({required this.akun, required this.orang});
  final Akun akun;
  final List<Akun> orang;

  @override
  State<_DaftarKaryawan> createState() => _DaftarKaryawanState();
}

class _DaftarKaryawanState extends State<_DaftarKaryawan> {
  final _cari = TextEditingController();

  @override
  void dispose() {
    _cari.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => HalamanLaut(
        tinggi: 170,
        kepala: KepalaLangit(
          judul: 'Karyawan',
          sub: '${widget.orang.length} orang terdaftar.',
          akun: widget.akun,
        ),
        isi: [
          ListenableBuilder(
            listenable: _cari,
            builder: (context, _) {
              final w = context.warna;
              final kata = _cari.text.trim().toLowerCase();
              final hasil = widget.orang
                  .where((a) =>
                      a.nama.toLowerCase().contains(kata) || a.email.toLowerCase().contains(kata))
                  .toList()
                ..sort((a, b) => a.nama.toLowerCase().compareTo(b.nama.toLowerCase()));
              // Satu lembar panjang, bukan kartu terpisah, supaya mudah dibandingkan.
              return Lembar(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Isian(label: 'Cari karyawan', contoh: 'Nama atau email', kendali: _cari),
                    const SizedBox(height: 12),
                    if (hasil.isEmpty)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 20),
                        child: Text(kata.isEmpty
                            ? 'Belum ada karyawan yang mendaftar.'
                            : 'Tidak ada karyawan bernama "${_cari.text.trim()}".'),
                      ),
                    for (final (i, a) in hasil.indexed)
                      Container(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        decoration: BoxDecoration(
                          border: i == 0 ? null : Border(top: BorderSide(color: w.garis)),
                        ),
                        child: _orang(w, a),
                      ),
                  ],
                ),
              );
            },
          ),
        ],
      );

  Widget _orang(Warna w, Akun a) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(a.nama,
                        style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
                    Text(a.email, style: TextStyle(fontSize: 14, color: w.tintaRedup)),
                  ],
                ),
              ),
              if (a.adaPengajuan) ...[
                const SizedBox(width: 10),
                Stempel(a.status, ukuran: 13, selesai: a.selesai!.isBefore(hariIni())),
              ],
            ],
          ),
          if (a.adaPengajuan)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                  '${rentang(a.mulai!, a.selesai!)}'
                  '${a.keterangan.isEmpty ? '' : ': ${a.keterangan}'}'),
            ),
          const SizedBox(height: 12),
          DeretJatah(sisa: a.sisaCuti),
          Text('Sisa ${a.sisaCuti} dari $jatahCuti hari',
              style: TextStyle(fontSize: 14, color: w.tintaRedup)),
        ],
      );
}
