import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'data/akun.dart';
import 'data/layanan.dart';
import 'halaman/hrd.dart';
import 'halaman/karyawan.dart';
import 'halaman/masuk.dart';
import 'kendali.dart';
import 'tampilan/komponen.dart';
import 'tampilan/tema.dart';

class Aplikasi extends StatelessWidget {
  const Aplikasi(this.kendali, {super.key});
  final Kendali kendali;

  @override
  Widget build(BuildContext context) => PenyediaKendali(
        kendali: kendali,
        child: ListenableBuilder(
          listenable: kendali,
          builder: (_, _) => MaterialApp(
            title: 'Tanggal Merah',
            debugShowCheckedModeBanner: false,
            locale: const Locale('id'),
            supportedLocales: const [Locale('id')],
            localizationsDelegates: GlobalMaterialLocalizations.delegates,
            theme: buatTema(Warna.siang),
            darkTheme: buatTema(Warna.gelap),
            themeMode: kendali.tema,
            home: Gerbang(key: ObjectKey(kendali.layanan), layanan: kendali.layanan),
          ),
        ),
      );
}

/// Memilih halaman menurut sesi: masuk, karyawan, atau HRD.
class Gerbang extends StatefulWidget {
  const Gerbang({super.key, required this.layanan});
  final LayananCuti layanan;

  @override
  State<Gerbang> createState() => _GerbangState();
}

class _GerbangState extends State<Gerbang> {
  late final _sesi = widget.layanan.sesi();

  @override
  Widget build(BuildContext context) => StreamBuilder<Sesi>(
        stream: _sesi,
        builder: (context, s) => AnimatedSwitcher(
          duration: Duration(milliseconds: context.tanpaGerak ? 0 : 350),
          child: switch (s.data) {
            null => const HalamanMemuat(),
            SesiKeluar() => const HalamanMasuk(),
            SesiTanpaData(:final pesan) => _TanpaData(pesan),
            SesiMasuk(:final akun) when akun.peran == Peran.hrd =>
              BerandaHrd(key: ValueKey('hrd-${akun.id}'), akun: akun),
            SesiMasuk(:final akun) =>
              BerandaKaryawan(key: ValueKey('karyawan-${akun.id}'), akun: akun),
          },
        ),
      );
}

class _TanpaData extends StatelessWidget {
  const _TanpaData(this.pesan);
  final String pesan;

  @override
  Widget build(BuildContext context) => Scaffold(
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Kosong(
              judul: pesan,
              isi: 'Keluar lalu masuk dengan akun lain, atau hubungi HRD.',
              tombol: 'Keluar',
              onTombol: () => Kendali.of(context).keluar(),
            ),
          ),
        ),
      );
}
