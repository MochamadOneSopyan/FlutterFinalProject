import 'package:flutter/material.dart';

import '../data/akun.dart';
import '../data/layanan.dart';
import '../data/tanggal.dart';
import '../kendali.dart';
import '../tampilan/kalender_sobek.dart';
import '../tampilan/komponen.dart';
import '../tampilan/lembar.dart';
import '../tampilan/tema.dart';

enum _Mode { masuk, daftar, lupa }

class HalamanMasuk extends StatefulWidget {
  const HalamanMasuk({super.key});

  @override
  State<HalamanMasuk> createState() => _HalamanMasukState();
}

class _HalamanMasukState extends State<HalamanMasuk> {
  final _form = GlobalKey<FormState>();
  final _nama = TextEditingController();
  final _email = TextEditingController();
  final _sandi = TextEditingController();
  final _ulang = TextEditingController();
  var _mode = _Mode.masuk;
  var _peran = Peran.karyawan;
  var _sembunyi = true;
  var _hari = hariIni();
  String? _galat;

  @override
  void dispose() {
    for (final c in [_nama, _email, _sandi, _ulang]) {
      c.dispose();
    }
    super.dispose();
  }

  void _pindah(_Mode m) => setState(() {
        _mode = m;
        _galat = null;
        _form.currentState?.reset();
      });

  Future<void> _kirim() async {
    setState(() => _galat = null);
    if (!_form.currentState!.validate()) return;
    final layanan = Kendali.of(context).layanan;
    final email = _email.text.trim();
    try {
      switch (_mode) {
        case _Mode.masuk:
          await layanan.masuk(email, _sandi.text);
        case _Mode.daftar:
          await layanan.daftar(_nama.text.trim(), email, _sandi.text, _peran);
        case _Mode.lupa:
          await layanan.lupaSandi(email);
          if (!mounted) return;
          beriTahu(context, 'Kalau $email terdaftar, tautan ganti sandi sudah dikirim.');
          _pindah(_Mode.masuk);
      }
    } on GalatCuti catch (e) {
      if (mounted) setState(() => _galat = e.pesan);
    }
  }

  Widget _muka(DateTime d) {
    final libur = Kendali.of(context).libur;
    final info = libur.pada(d);
    return MukaKalender.tanggal(
      d,
      merah: libur.tanggalMerah(d),
      catatan: info?.nama ?? (d == hariIni() ? 'Hari ini' : ''),
    );
  }

  @override
  Widget build(BuildContext context) {
    final w = context.warna;
    return Scaffold(
      body: HalamanLaut(
        tinggi: 420,
        kepala: Column(
          children: [
            const SizedBox(height: 22),
            Semantics(
              header: true,
              child: Text('Tanggal Merah', style: slab.copyWith(fontSize: 34, color: w.diLangit)),
            ),
            const SizedBox(height: 4),
            Text('Ajukan cuti, tunggu cap, lalu berangkat.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: w.diLangit)),
            const SizedBox(height: 18),
            KalenderSobek(
              label: 'Sobek kalender, ${tanggalLengkap(_hari)}',
              depan: _muka(_hari),
              belakang: _muka(tambahHari(_hari, 1)),
              onSobek: () => setState(() => _hari = tambahHari(_hari, 1)),
            ),
            const SizedBox(height: 26),
          ],
        ),
        isi: [_formulir(w), _simulasi(w)],
      ),
    );
  }

  Widget _formulir(Warna w) {
    final (judul, tombol) = switch (_mode) {
      _Mode.masuk => ('Masuk', 'Masuk'),
      _Mode.daftar => ('Daftar akun', 'Daftar'),
      _Mode.lupa => ('Lupa kata sandi', 'Kirim tautan'),
    };
    return Lembar(
      child: AutofillGroup(
        child: Form(
          key: _form,
          child: AnimatedSize(
            duration: Duration(milliseconds: context.tanpaGerak ? 1 : 240),
            curve: Curves.easeOutCubic,
            alignment: Alignment.topCenter,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(judul, style: slab.copyWith(fontSize: 24, color: w.tinta)),
                if (_mode == _Mode.lupa)
                  const Padding(
                    padding: EdgeInsets.only(top: 6),
                    child: Text('Tautan untuk membuat sandi baru dikirim ke emailmu.'),
                  ),
                if (_mode == _Mode.daftar)
                  Isian(
                    label: 'Nama lengkap',
                    contoh: 'Contoh: Rani Pratiwi',
                    kendali: _nama,
                    isiOtomatis: const [AutofillHints.name],
                    periksa: (v) => v.trim().isEmpty ? 'Isi nama lengkapmu.' : null,
                  ),
                Isian(
                  label: 'Email',
                  contoh: 'nama@perusahaan.com',
                  kendali: _email,
                  jenis: TextInputType.emailAddress,
                  isiOtomatis: const [AutofillHints.email],
                  periksa: (v) => RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(v.trim())
                      ? null
                      : 'Tulis alamat email yang lengkap.',
                  onSelesai: _mode == _Mode.lupa ? _kirim : null,
                ),
                if (_mode != _Mode.lupa)
                  Isian(
                    label: 'Kata sandi',
                    contoh: 'Minimal 6 karakter',
                    kendali: _sandi,
                    rahasia: _sembunyi,
                    onLihat: () => setState(() => _sembunyi = !_sembunyi),
                    isiOtomatis: [
                      _mode == _Mode.daftar ? AutofillHints.newPassword : AutofillHints.password
                    ],
                    periksa: (v) => v.length < 6 ? 'Kata sandi minimal 6 karakter.' : null,
                    onSelesai: _mode == _Mode.masuk ? _kirim : null,
                  ),
                if (_mode == _Mode.daftar) ...[
                  Isian(
                    label: 'Ulangi kata sandi',
                    contoh: 'Tulis sandi yang sama',
                    kendali: _ulang,
                    rahasia: _sembunyi,
                    isiOtomatis: const [AutofillHints.newPassword],
                    periksa: (v) => v != _sandi.text ? 'Kedua sandi belum sama.' : null,
                    onSelesai: _kirim,
                  ),
                  const SizedBox(height: 16),
                  const Text('Daftar sebagai', style: TextStyle(fontWeight: FontWeight.w600)),
                  const SizedBox(height: 6),
                  SegmentedButton<Peran>(
                    showSelectedIcon: false,
                    segments: [
                      for (final p in Peran.values) ButtonSegment(value: p, label: Text(p.kode)),
                    ],
                    selected: {_peran},
                    onSelectionChanged: (s) => setState(() => _peran = s.first),
                  ),
                ],
                if (_galat != null)
                  Padding(padding: const EdgeInsets.only(top: 16), child: PesanGalat(_galat!)),
                const SizedBox(height: 20),
                TombolKerja(teks: tombol, onTekan: _kirim),
                const SizedBox(height: 6),
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  children: _mode == _Mode.masuk
                      ? [
                          TextButton(
                              onPressed: () => _pindah(_Mode.daftar),
                              child: const Text('Daftar akun')),
                          TextButton(
                              onPressed: () => _pindah(_Mode.lupa),
                              child: const Text('Lupa kata sandi')),
                        ]
                      : [
                          TextButton(
                              onPressed: () => _pindah(_Mode.masuk),
                              child: const Text('Kembali ke masuk')),
                        ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _simulasi(Warna w) {
    final kendali = Kendali.of(context);
    final gaya = OutlinedButton.styleFrom(
      foregroundColor: w.diLaut,
      side: BorderSide(color: w.diLautRedup, width: 1.5),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const JudulLaut('Coba tanpa akun',
            sub: 'Simulasi memakai data contoh. Tidak ada yang dikirim ke server.'),
        Row(
          children: [
            Expanded(
              child: OutlinedButton(
                style: gaya,
                onPressed: () => kendali.mulaiSimulasi(Peran.karyawan),
                child: const Text('Karyawan'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: OutlinedButton(
                style: gaya,
                onPressed: () => kendali.mulaiSimulasi(Peran.hrd),
                child: const Text('HRD'),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// Isian dengan label di atas dan contoh isi di dalam.
class Isian extends StatelessWidget {
  const Isian({
    super.key,
    required this.label,
    required this.contoh,
    required this.kendali,
    this.periksa,
    this.jenis,
    this.rahasia = false,
    this.onLihat,
    this.isiOtomatis,
    this.onSelesai,
    this.baris = 1,
    this.maks,
  });

  final String label, contoh;
  final TextEditingController kendali;
  final String? Function(String)? periksa;
  final TextInputType? jenis;
  final bool rahasia;
  final VoidCallback? onLihat;
  final List<String>? isiOtomatis;
  final VoidCallback? onSelesai;
  final int baris;
  final int? maks;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ExcludeSemantics(
                child: Text(label, style: const TextStyle(fontWeight: FontWeight.w600))),
            const SizedBox(height: 6),
            Semantics(
              container: true,
              label: label,
              child: TextFormField(
                controller: kendali,
                obscureText: rahasia,
                keyboardType: jenis,
                autofillHints: isiOtomatis,
                minLines: baris,
                maxLines: baris,
                maxLength: maks,
                textInputAction: onSelesai != null ? TextInputAction.done : TextInputAction.next,
                onFieldSubmitted: (_) => onSelesai?.call(),
                validator: periksa == null ? null : (v) => periksa!(v ?? ''),
                decoration: InputDecoration(
                  hintText: contoh,
                  suffixIcon: onLihat == null
                      ? null
                      : IconButton(
                          tooltip: rahasia ? 'Lihat sandi' : 'Sembunyikan sandi',
                          onPressed: onLihat,
                          icon: Icon(rahasia
                              ? Icons.visibility_outlined
                              : Icons.visibility_off_outlined),
                        ),
                ),
              ),
            ),
          ],
        ),
      );
}
