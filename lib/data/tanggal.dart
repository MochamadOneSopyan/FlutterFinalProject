/// Pembantu tanggal. Semua tanggal di aplikasi dipotong ke tengah malam lokal
/// supaya bisa dibandingkan langsung.
library;

const namaBulan = [
  'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni', //
  'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember',
];

const namaHari = [
  'Senin', 'Selasa', 'Rabu', 'Kamis', 'Jumat', 'Sabtu', 'Minggu', //
];

DateTime tanggalSaja(DateTime d) => DateTime(d.year, d.month, d.day);

DateTime hariIni() => tanggalSaja(DateTime.now());

DateTime tambahHari(DateTime d, int n) => DateTime(d.year, d.month, d.day + n);

/// Selisih hari kalender. Lewat UTC supaya tidak meleset saat jam musim panas.
int selisihHari(DateTime dari, DateTime ke) => DateTime.utc(ke.year, ke.month, ke.day)
    .difference(DateTime.utc(dari.year, dari.month, dari.day))
    .inDays;

String hariPendek(DateTime d) => namaHari[d.weekday - 1].substring(0, 3);

String bulanPendek(DateTime d) => namaBulan[d.month - 1].substring(0, 3);

/// 4 Januari 2027
String tanggalPanjang(DateTime d) => '${d.day} ${namaBulan[d.month - 1]} ${d.year}';

/// Senin, 4 Januari 2027
String tanggalLengkap(DateTime d) => '${namaHari[d.weekday - 1]}, ${tanggalPanjang(d)}';

/// "4 Jan 2027", "4 sampai 6 Jan 2027", "30 Des 2026 sampai 2 Jan 2027".
String rentang(DateTime a, DateTime b) {
  final akhir = '${b.day} ${bulanPendek(b)} ${b.year}';
  if (a == b) return akhir;
  if (a.year == b.year && a.month == b.month) return '${a.day} sampai $akhir';
  if (a.year == b.year) return '${a.day} ${bulanPendek(a)} sampai $akhir';
  return '${a.day} ${bulanPendek(a)} ${a.year} sampai $akhir';
}
