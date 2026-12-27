import 'akun.dart';

/// Kesalahan yang pesannya boleh langsung ditampilkan ke pengguna.
class GalatCuti implements Exception {
  const GalatCuti(this.pesan);
  final String pesan;
  @override
  String toString() => pesan;
}

sealed class Sesi {
  const Sesi();
}

class SesiKeluar extends Sesi {
  const SesiKeluar();
}

/// Berhasil masuk, tetapi dokumen `users` miliknya tidak bisa dibaca.
class SesiTanpaData extends Sesi {
  const SesiTanpaData(this.pesan);
  final String pesan;
}

class SesiMasuk extends Sesi {
  const SesiMasuk(this.akun);
  final Akun akun;
}

abstract class LayananCuti {
  bool get simulasi;

  Stream<Sesi> sesi();
  Stream<List<Akun>> semuaKaryawan();

  Future<void> masuk(String email, String sandi);
  Future<void> daftar(String nama, String email, String sandi, Peran peran);
  Future<void> lupaSandi(String email);
  Future<void> keluar();

  Future<void> ajukan(Akun akun, DateTime mulai, DateTime selesai, String keterangan);

  /// [dilihat] adalah pengajuan yang sedang dibaca HRD. Kalau isinya sudah
  /// berubah di server, keputusan dibatalkan.
  Future<void> setujui(Akun dilihat);
  Future<void> tolak(Akun dilihat);
}

/// Aturan yang dipakai Firebase dan simulasi sebelum pengajuan diputuskan.
void periksaKeputusan(Akun dilihat, Akun terbaru, {required bool setuju}) {
  if (terbaru.status != StatusCuti.menunggu) {
    throw const GalatCuti('Pengajuan ini sudah dijawab.');
  }
  if (terbaru.mulai != dilihat.mulai ||
      terbaru.selesai != dilihat.selesai ||
      terbaru.keterangan != dilihat.keterangan) {
    throw const GalatCuti('Pengajuan ini baru saja diubah. Periksa lagi isinya.');
  }
  if (setuju && !terbaru.sisaCukup) {
    throw GalatCuti('Sisa cuti ${terbaru.namaDepan} tinggal ${terbaru.sisaCuti} hari.');
  }
}
