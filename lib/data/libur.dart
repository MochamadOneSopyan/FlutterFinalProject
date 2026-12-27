import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import 'tanggal.dart';

class Libur {
  const Libur(this.nama, {this.cutiBersama = false});
  final String nama;
  final bool cutiBersama;
}

/// Saran cuti di hari kejepit: ambil [mulai] sampai [selesai], lalu libur
/// tanpa putus dari [liburMulai] sampai [liburSelesai].
class HariKejepit {
  const HariKejepit(this.mulai, this.selesai, this.liburMulai, this.liburSelesai);
  final DateTime mulai, selesai, liburMulai, liburSelesai;
  int get cuti => selisihHari(mulai, selesai) + 1;
  int get libur => selisihHari(liburMulai, liburSelesai) + 1;
}

/// Hari libur nasional. Tahun 2026 dan 2027 tersimpan di aplikasi, jadi kalender
/// tetap terisi tanpa internet. Tahun lain diambil dari API.
class KalenderLibur extends ChangeNotifier {
  KalenderLibur() {
    _bawaan.forEach((tahun, daftar) {
      daftar.forEach((kunci, libur) {
        final [bulan, hari] = kunci.split('-').map(int.parse).toList();
        _data[DateTime(tahun, bulan, hari)] = libur;
      });
    });
  }

  final _data = <DateTime, Libur>{};

  Libur? pada(DateTime d) => _data[tanggalSaja(d)];

  bool tanggalMerah(DateTime d) => d.weekday == DateTime.sunday || (pada(d)?.cutiBersama == false);

  bool tidakKerja(DateTime d) => d.weekday >= DateTime.saturday || pada(d) != null;

  List<MapEntry<DateTime, Libur>> bulan(DateTime b) =>
      _data.entries.where((e) => e.key.year == b.year && e.key.month == b.month).toList()
        ..sort((a, b) => a.key.compareTo(b.key));

  /// Mencari satu atau dua hari kerja yang diapit hari libur.
  List<HariKejepit> hariKejepit(DateTime dari, {int maksCuti = 2, int jangkauan = 180}) {
    final hasil = <HariKejepit>[];
    var d = tambahHari(dari, 1);
    final batas = tambahHari(dari, jangkauan);
    while (d.isBefore(batas)) {
      if (tidakKerja(d) || !tidakKerja(tambahHari(d, -1))) {
        d = tambahHari(d, 1);
        continue;
      }
      var akhir = d;
      while (!tidakKerja(tambahHari(akhir, 1)) && selisihHari(d, akhir) < maksCuti) {
        akhir = tambahHari(akhir, 1);
      }
      if (selisihHari(d, akhir) < maksCuti) {
        var awalLibur = tambahHari(d, -1);
        while (tidakKerja(tambahHari(awalLibur, -1))) {
          awalLibur = tambahHari(awalLibur, -1);
        }
        var akhirLibur = tambahHari(akhir, 1);
        while (tidakKerja(tambahHari(akhirLibur, 1))) {
          akhirLibur = tambahHari(akhirLibur, 1);
        }
        hasil.add(HariKejepit(d, akhir, awalLibur, akhirLibur));
      }
      d = tambahHari(akhir, 1);
    }
    return hasil;
  }

  Future<void> muatDariInternet() async {
    try {
      final jawaban = await http
          .get(Uri.parse('https://api-harilibur.vercel.app/api'))
          .timeout(const Duration(seconds: 10));
      if (jawaban.statusCode != 200) return;
      gabung(jsonDecode(jawaban.body) as List<dynamic>);
    } catch (_) {
      // Tanpa internet, daftar bawaan tetap dipakai.
    }
  }

  @visibleForTesting
  void gabung(List<dynamic> daftar) {
    for (final butir in daftar.whereType<Map<String, dynamic>>()) {
      if (butir['is_national_holiday'] != true) continue;
      // API kadang menulis tanggal tanpa nol di depan, misalnya 2026-05-1.
      final bagian = '${butir['holiday_date']}'.split('-').map(int.tryParse).toList();
      if (bagian.length != 3 || bagian.contains(null)) continue;
      final tanggal = DateTime(bagian[0]!, bagian[1]!, bagian[2]!);
      if (_bawaan.containsKey(tanggal.year)) continue;
      _data[tanggal] = Libur('${butir['holiday_name']}');
    }
    notifyListeners();
  }
}

/// Sumber: SKB 3 Menteri tentang Hari Libur Nasional dan Cuti Bersama
/// 2026 dan 2027 (setneg.go.id).
const _bawaan = <int, Map<String, Libur>>{
  2026: {
    '1-1': Libur('Tahun Baru 2026'),
    '1-16': Libur('Isra Mikraj Nabi Muhammad SAW'),
    '2-16': Libur('Cuti bersama Imlek', cutiBersama: true),
    '2-17': Libur('Tahun Baru Imlek 2577'),
    '3-18': Libur('Cuti bersama Nyepi', cutiBersama: true),
    '3-19': Libur('Hari Suci Nyepi'),
    '3-20': Libur('Cuti bersama Idulfitri', cutiBersama: true),
    '3-21': Libur('Idulfitri 1447 H'),
    '3-22': Libur('Idulfitri 1447 H'),
    '3-23': Libur('Cuti bersama Idulfitri', cutiBersama: true),
    '3-24': Libur('Cuti bersama Idulfitri', cutiBersama: true),
    '4-3': Libur('Wafat Yesus Kristus'),
    '4-5': Libur('Paskah'),
    '5-1': Libur('Hari Buruh Internasional'),
    '5-14': Libur('Kenaikan Yesus Kristus'),
    '5-15': Libur('Cuti bersama Kenaikan', cutiBersama: true),
    '5-27': Libur('Iduladha 1447 H'),
    '5-28': Libur('Cuti bersama Iduladha', cutiBersama: true),
    '5-31': Libur('Hari Raya Waisak 2570'),
    '6-1': Libur('Hari Lahir Pancasila'),
    '6-16': Libur('Tahun Baru Islam 1448 H'),
    '8-17': Libur('Hari Kemerdekaan RI'),
    '8-25': Libur('Maulid Nabi Muhammad SAW'),
    '12-24': Libur('Cuti bersama Natal', cutiBersama: true),
    '12-25': Libur('Hari Raya Natal'),
  },
  2027: {
    '1-1': Libur('Tahun Baru 2027'),
    '1-5': Libur('Isra Mikraj Nabi Muhammad SAW'),
    '2-5': Libur('Cuti bersama Imlek', cutiBersama: true),
    '2-6': Libur('Tahun Baru Imlek 2578'),
    '3-8': Libur('Hari Suci Nyepi'),
    '3-9': Libur('Cuti bersama Idulfitri', cutiBersama: true),
    '3-10': Libur('Idulfitri 1448 H'),
    '3-11': Libur('Idulfitri 1448 H'),
    '3-12': Libur('Cuti bersama Idulfitri', cutiBersama: true),
    '3-15': Libur('Cuti bersama Idulfitri', cutiBersama: true),
    '3-25': Libur('Cuti bersama Wafat Yesus Kristus', cutiBersama: true),
    '3-26': Libur('Wafat Yesus Kristus'),
    '3-28': Libur('Paskah'),
    '5-1': Libur('Hari Buruh Internasional'),
    '5-6': Libur('Kenaikan Yesus Kristus'),
    '5-17': Libur('Iduladha 1448 H'),
    '5-18': Libur('Cuti bersama Iduladha', cutiBersama: true),
    '5-19': Libur('Cuti bersama Waisak', cutiBersama: true),
    '5-20': Libur('Hari Raya Waisak 2571'),
    '6-1': Libur('Hari Lahir Pancasila'),
    '6-6': Libur('Tahun Baru Islam 1449 H'),
    '8-15': Libur('Maulid Nabi Muhammad SAW'),
    '8-17': Libur('Hari Kemerdekaan RI'),
    '12-24': Libur('Cuti bersama Natal', cutiBersama: true),
    '12-25': Libur('Hari Raya Natal'),
    '12-26': Libur('Isra Mikraj Nabi Muhammad SAW'),
  },
};
