import 'tanggal.dart';

/// Jatah cuti setahun, sama dengan nilai awal saat akun dibuat.
const jatahCuti = 12;

enum Peran {
  karyawan('Karyawan'),
  hrd('HRD');

  const Peran(this.kode);

  /// Nilai yang tersimpan di Firestore.
  final String kode;
}

enum StatusCuti {
  belumAda(''),
  menunggu('Pending'),
  disetujui('Approved'),
  ditolak('Rejected');

  const StatusCuti(this.kode);

  /// Nilai yang tersimpan di Firestore.
  final String kode;
}

/// Satu dokumen di koleksi `users`: akun beserta pengajuan cuti terakhirnya.
class Akun {
  const Akun({
    required this.id,
    required this.nama,
    required this.email,
    required this.peran,
    this.sisaCuti = jatahCuti,
    this.mulai,
    this.selesai,
    this.keterangan = '',
    this.status = StatusCuti.belumAda,
  });

  /// Membaca dokumen Firestore, termasuk yang dibuat versi lama aplikasi.
  factory Akun.dariData(String id, Map<String, dynamic> data) {
    final awal = data['tanggalawal'];
    final akhir = data['tanggalakhir'];
    final mulai = awal is String ? DateTime.tryParse(awal) : null;
    final selesai = akhir is String ? DateTime.tryParse(akhir) : null;

    var status = StatusCuti.values.firstWhere(
      (s) => s.kode == data['status'],
      orElse: () => StatusCuti.belumAda,
    );
    // Versi lama memberi status Pending dan tanggal bertipe Timestamp pada akun
    // yang baru daftar. Akun seperti itu belum pernah mengajukan cuti.
    if (mulai == null || selesai == null) status = StatusCuti.belumAda;

    return Akun(
      id: id,
      nama: '${data['name'] ?? ''}',
      email: '${data['email'] ?? ''}',
      peran: data['role'] == Peran.hrd.kode ? Peran.hrd : Peran.karyawan,
      sisaCuti: (data['jumlahCuti'] as num?)?.toInt() ?? 0,
      mulai: mulai == null ? null : tanggalSaja(mulai),
      selesai: selesai == null ? null : tanggalSaja(selesai),
      keterangan: '${data['keterangan'] ?? ''}',
      status: status,
    );
  }

  final String id;
  final String nama;
  final String email;
  final Peran peran;
  final int sisaCuti;
  final DateTime? mulai;
  final DateTime? selesai;
  final String keterangan;
  final StatusCuti status;

  bool get adaPengajuan => status != StatusCuti.belumAda && mulai != null && selesai != null;

  /// Lama cuti dalam hari kalender, hari pertama dan terakhir ikut dihitung.
  int get lama => adaPengajuan ? selisihHari(mulai!, selesai!) + 1 : 0;

  bool get sisaCukup => lama <= sisaCuti;

  String get namaDepan => nama.trim().split(' ').first;

  String get inisial {
    final kata = nama.trim().split(RegExp(r'\s+')).where((k) => k.isNotEmpty);
    return kata.take(2).map((k) => k[0].toUpperCase()).join();
  }

  bool cutiPada(DateTime d) =>
      status == StatusCuti.disetujui && adaPengajuan && !d.isBefore(mulai!) && !d.isAfter(selesai!);

  Akun salin({
    int? sisaCuti,
    DateTime? mulai,
    DateTime? selesai,
    String? keterangan,
    StatusCuti? status,
  }) =>
      Akun(
        id: id,
        nama: nama,
        email: email,
        peran: peran,
        sisaCuti: sisaCuti ?? this.sisaCuti,
        mulai: mulai ?? this.mulai,
        selesai: selesai ?? this.selesai,
        keterangan: keterangan ?? this.keterangan,
        status: status ?? this.status,
      );
}
