import 'dart:async';

import 'akun.dart';
import 'layanan.dart';
import 'tanggal.dart';

/// Data contoh di memori. Tidak menyentuh Firebase dan hilang saat aplikasi
/// ditutup.
class LayananSimulasi implements LayananCuti {
  LayananSimulasi({Peran? masukSebagai}) {
    if (masukSebagai != null) _saya = idContoh(masukSebagai);
  }

  static String idContoh(Peran peran) => peran == Peran.hrd ? 'bagas' : 'rani';

  final _berubah = StreamController<void>.broadcast();
  final Map<String, Akun> _data = {for (final a in _contoh()) a.id: a};
  String? _saya;

  @override
  bool get simulasi => true;

  void gantiPeran(Peran peran) => _masukSebagai(idContoh(peran));

  Stream<T> _pantau<T>(T Function() baca) async* {
    yield baca();
    yield* _berubah.stream.map((_) => baca());
  }

  @override
  Stream<Sesi> sesi() =>
      _pantau(() => _saya == null ? const SesiKeluar() : SesiMasuk(_data[_saya]!));

  @override
  Stream<List<Akun>> semuaKaryawan() =>
      _pantau(() => _data.values.where((a) => a.peran == Peran.karyawan).toList());

  @override
  Future<void> masuk(String email, String sandi) async {
    final cocok = _data.values.where((a) => a.email == email);
    _masukSebagai(cocok.isEmpty ? idContoh(Peran.karyawan) : cocok.first.id);
  }

  void _masukSebagai(String id) {
    _saya = id;
    _berubah.add(null);
  }

  @override
  Future<void> daftar(String nama, String email, String sandi, Peran peran) async {
    _data[email] = Akun(id: email, nama: nama, email: email, peran: peran);
    _masukSebagai(email);
  }

  @override
  Future<void> lupaSandi(String email) async {}

  @override
  Future<void> keluar() async {
    _saya = null;
    _berubah.add(null);
  }

  @override
  Future<void> ajukan(Akun akun, DateTime mulai, DateTime selesai, String keterangan) async {
    _ubah(akun.id, (a) => a.salin(
          mulai: mulai,
          selesai: selesai,
          keterangan: keterangan,
          status: StatusCuti.menunggu,
        ));
  }

  @override
  Future<void> setujui(Akun dilihat) async {
    periksaKeputusan(dilihat, _data[dilihat.id]!, setuju: true);
    _ubah(dilihat.id,
        (a) => a.salin(status: StatusCuti.disetujui, sisaCuti: a.sisaCuti - a.lama));
  }

  @override
  Future<void> tolak(Akun dilihat) async {
    periksaKeputusan(dilihat, _data[dilihat.id]!, setuju: false);
    _ubah(dilihat.id, (a) => a.salin(status: StatusCuti.ditolak));
  }

  void _ubah(String id, Akun Function(Akun) ubah) {
    _data[id] = ubah(_data[id]!);
    _berubah.add(null);
  }

  static List<Akun> _contoh() {
    final kini = hariIni();
    // Senin beberapa pekan lagi, supaya contohnya selalu jatuh di hari kerja.
    DateTime pekan(int n, [int hari = 0]) => tambahHari(kini, 8 - kini.weekday + n * 7 + hari);

    Akun orang(
      String id,
      String nama,
      int sisa, [
      StatusCuti status = StatusCuti.belumAda,
      DateTime? mulai,
      int lama = 1,
      String keterangan = '',
    ]) =>
        Akun(
          id: id,
          nama: nama,
          email: '$id@contoh.id',
          peran: Peran.karyawan,
          sisaCuti: sisa,
          mulai: mulai,
          selesai: mulai == null ? null : tambahHari(mulai, lama - 1),
          keterangan: keterangan,
          status: status,
        );

    return [
      const Akun(id: 'bagas', nama: 'Bagas Wicaksono', email: 'bagas@contoh.id', peran: Peran.hrd),
      orang('rani', 'Rani Pratiwi', 8, StatusCuti.disetujui, pekan(3, 3), 2,
          'Wisuda adik di Malang'),
      orang('dimas', 'Dimas Saputra', 10, StatusCuti.menunggu, pekan(1), 3,
          'Pulang kampung ke Solo'),
      orang('sari', 'Sari Wulandari', 6, StatusCuti.menunggu, pekan(2, 2), 1,
          'Mengurus perpanjangan paspor'),
      orang('andi', 'Andi Kurniawan', 1, StatusCuti.menunggu, pekan(3, 2), 3,
          'Liburan keluarga ke Lombok'),
      orang('yusuf', 'Yusuf Hidayat', 7, StatusCuti.disetujui, tambahHari(kini, -1), 4,
          'Menemani istri melahirkan'),
      orang('maya', 'Maya Lestari', 4, StatusCuti.ditolak, pekan(2), 5, 'Mendaki Gunung Rinjani'),
      orang('putu', 'Putu Ariani', 12),
    ];
  }
}
