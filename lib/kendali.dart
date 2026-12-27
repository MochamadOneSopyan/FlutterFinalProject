import 'package:flutter/material.dart';

import 'data/akun.dart';
import 'data/layanan.dart';
import 'data/layanan_simulasi.dart';
import 'data/libur.dart';

enum Suasana { siang, malam, ikutJam }

bool sudahMalam(DateTime t) => t.hour >= 18 || t.hour < 5;

/// Keadaan yang dipakai seluruh aplikasi: layanan data, hari libur, dan tema.
class Kendali extends ChangeNotifier {
  Kendali(this._utama, this.libur) : _layanan = _utama;

  final LayananCuti _utama;
  final KalenderLibur libur;
  LayananCuti _layanan;
  Suasana _suasana = Suasana.ikutJam;

  LayananCuti get layanan => _layanan;
  Suasana get suasana => _suasana;

  ThemeMode get tema => switch (_suasana) {
        Suasana.siang => ThemeMode.light,
        Suasana.malam => ThemeMode.dark,
        Suasana.ikutJam => sudahMalam(DateTime.now()) ? ThemeMode.dark : ThemeMode.light,
      };

  void aturSuasana(Suasana s) {
    _suasana = s;
    notifyListeners();
  }

  void mulaiSimulasi(Peran peran) {
    final kini = _layanan;
    if (kini is LayananSimulasi) {
      kini.gantiPeran(peran);
    } else {
      _layanan = LayananSimulasi(masukSebagai: peran);
      notifyListeners();
    }
  }

  Future<void> keluar() async {
    await _layanan.keluar();
    if (_layanan != _utama) {
      _layanan = _utama;
      notifyListeners();
    }
  }

  static Kendali of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<PenyediaKendali>()!.notifier!;
}

class PenyediaKendali extends InheritedNotifier<Kendali> {
  const PenyediaKendali({super.key, required Kendali kendali, required super.child})
      : super(notifier: kendali);
}
