import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'aplikasi.dart';
import 'data/layanan_firebase.dart';
import 'data/layanan_simulasi.dart';
import 'data/libur.dart';
import 'kendali.dart';

/// `flutter run --dart-define=SIMULASI=true` menjalankan aplikasi dengan data
/// contoh, tanpa Firebase.
const _simulasi = bool.fromEnvironment('SIMULASI');

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  LicenseRegistry.addLicense(() async* {
    yield const LicenseEntryWithLineBreaks(
      ['Alfa Slab One', 'Plus Jakarta Sans'],
      'Kedua huruf ini berlisensi SIL Open Font License 1.1 (openfontlicense.org).',
    );
  });
  final libur = KalenderLibur();
  if (!_simulasi) libur.muatDariInternet();
  runApp(Aplikasi(Kendali(_simulasi ? LayananSimulasi() : LayananFirebase(), libur)));
}
