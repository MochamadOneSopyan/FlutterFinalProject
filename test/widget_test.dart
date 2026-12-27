import 'package:flutter/material.dart';
import 'package:flutter_pengajuan_cuti/aplikasi.dart';
import 'package:flutter_pengajuan_cuti/data/akun.dart';
import 'package:flutter_pengajuan_cuti/data/layanan.dart';
import 'package:flutter_pengajuan_cuti/data/layanan_simulasi.dart';
import 'package:flutter_pengajuan_cuti/data/libur.dart';
import 'package:flutter_pengajuan_cuti/data/tanggal.dart';
import 'package:flutter_pengajuan_cuti/kendali.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Akun', () {
    test('membaca pengajuan yang disimpan aplikasi', () {
      final a = Akun.dariData('1', {
        'name': 'Rani Pratiwi',
        'email': 'rani@contoh.id',
        'role': 'Karyawan',
        'tanggalawal': '2027-01-04 09:12:00.000',
        'tanggalakhir': '2027-01-06 09:12:00.000',
        'keterangan': 'Pulang',
        'jumlahCuti': 8,
        'status': 'Pending',
      });
      expect(a.status, StatusCuti.menunggu);
      expect(a.lama, 3);
      expect(a.inisial, 'RP');
    });

    test('akun baru versi lama tidak dianggap sedang mengajukan', () {
      final a = Akun.dariData('1', {
        'name': 'Baru',
        'role': 'Karyawan',
        'tanggalawal': DateTime(2023), // Firestore: Timestamp, bukan teks.
        'tanggalakhir': DateTime(2023),
        'jumlahCuti': 12,
        'status': 'Pending',
      });
      expect(a.status, StatusCuti.belumAda);
      expect(a.adaPengajuan, isFalse);
    });
  });

  group('KalenderLibur', () {
    final libur = KalenderLibur();

    test('mengenali tanggal merah dan cuti bersama', () {
      expect(libur.tanggalMerah(DateTime(2027, 1, 5)), isTrue);
      expect(libur.tanggalMerah(DateTime(2027, 3, 9)), isFalse);
      expect(libur.tidakKerja(DateTime(2027, 3, 9)), isTrue);
    });

    test('jumlah hari sama dengan SKB 3 Menteri', () {
      for (final (tahun, nasional) in [(2026, 17), (2027, 18)]) {
        final semua = [for (var b = 1; b <= 12; b++) ...libur.bulan(DateTime(tahun, b))];
        expect(semua.where((e) => !e.value.cutiBersama).length, nasional);
        expect(semua.where((e) => e.value.cutiBersama).length, 8);
      }
    });

    test('menemukan hari kejepit 4 Januari 2027', () {
      final h = libur.hariKejepit(DateTime(2026, 12, 27)).firstWhere((h) => h.mulai.month == 1);
      expect(h.mulai, DateTime(2027, 1, 4));
      expect(h.selesai, DateTime(2027, 1, 4));
      expect(h.liburMulai, DateTime(2027, 1, 1));
      expect(h.libur, 5);
    });

    test('API menambah tahun lain tanpa menimpa daftar bawaan', () {
      final l = KalenderLibur()
        ..gabung([
          {'holiday_date': '2028-05-1', 'holiday_name': 'Buruh', 'is_national_holiday': true},
          {'holiday_date': '2027-01-04', 'holiday_name': 'Salah', 'is_national_holiday': true},
          {'holiday_date': '2028-05-02', 'holiday_name': 'Bukan', 'is_national_holiday': false},
        ]);
      expect(l.pada(DateTime(2028, 5, 1))?.nama, 'Buruh');
      expect(l.pada(DateTime(2027, 1, 4)), isNull);
      expect(l.pada(DateTime(2028, 5, 2)), isNull);
    });
  });

  group('Keputusan HRD', () {
    Future<Akun> ambil(LayananSimulasi l, String id) async =>
        (await l.semuaKaryawan().first).firstWhere((a) => a.id == id);

    test('menyetujui memotong jatah sekali saja', () async {
      final l = LayananSimulasi();
      final dimas = await ambil(l, 'dimas');
      await l.setujui(dimas);
      expect((await ambil(l, 'dimas')).sisaCuti, 7);
      await expectLater(l.setujui(dimas), throwsA(isA<GalatCuti>()));
      expect((await ambil(l, 'dimas')).sisaCuti, 7);
    });

    test('menolak tidak memotong jatah', () async {
      final l = LayananSimulasi();
      await l.tolak(await ambil(l, 'dimas'));
      expect((await ambil(l, 'dimas')).sisaCuti, 10);
    });

    test('tidak bisa disetujui kalau jatah kurang atau isinya berubah', () async {
      final l = LayananSimulasi();
      await expectLater(l.setujui(await ambil(l, 'andi')), throwsA(isA<GalatCuti>()));
      final lama = await ambil(l, 'sari');
      await l.ajukan(lama, lama.mulai!, tambahHari(lama.selesai!, 3), 'Diubah');
      await expectLater(l.setujui(lama), throwsA(isA<GalatCuti>()));
    });
  });

  group('Tampilan', () {
    Future<void> buka(WidgetTester t, {Size ukuran = const Size(390, 844), double huruf = 1}) async {
      t.view.physicalSize = ukuran;
      t.view.devicePixelRatio = 1;
      t.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      t.platformDispatcher.textScaleFactorTestValue = huruf;
      addTearDown(t.view.reset);
      addTearDown(t.platformDispatcher.clearAllTestValues);
      await t.pumpWidget(Aplikasi(Kendali(LayananSimulasi(), KalenderLibur())));
      await t.pumpAndSettle();
    }

    Future<void> tekan(WidgetTester t, Finder f) async {
      await t.ensureVisible(f);
      await t.pumpAndSettle();
      await t.tap(f);
      await t.pumpAndSettle();
    }

    testWidgets('formulir masuk memeriksa isian', (t) async {
      await buka(t);
      await tekan(t, find.widgetWithText(FilledButton, 'Masuk'));
      expect(find.text('Tulis alamat email yang lengkap.'), findsOneWidget);
      expect(find.text('Kata sandi minimal 6 karakter.'), findsOneWidget);
    });

    testWidgets('karyawan mengajukan, HRD menyetujui, jatah berkurang', (t) async {
      await buka(t);
      await tekan(t, find.widgetWithText(OutlinedButton, 'Karyawan'));
      await tekan(t, find.text('Ajukan'));
      await tekan(t, find.byTooltip('Bulan berikutnya'));
      final kini = hariIni();
      final b = DateTime(kini.year, kini.month + 1);
      await tekan(t, find.byKey(ValueKey('tgl-${b.year}-${b.month}-11')).first);
      await tekan(t, find.byKey(ValueKey('tgl-${b.year}-${b.month}-12')).first);
      await t.enterText(find.byType(TextFormField), 'Menjenguk nenek');
      await tekan(t, find.text('Ajukan cuti 2 hari'));
      expect(find.text('Menunggu'), findsWidgets);
      expect(find.text('HRD belum menjawab.'), findsOneWidget);

      await tekan(t, find.byTooltip('Akun dan tampilan').last);
      await tekan(t, find.text('Lihat sebagai HRD'));
      while (find.text('Rani Pratiwi').evaluate().isEmpty) {
        await tekan(t, find.text('Tolak'));
      }
      await tekan(t, find.text('Setujui'));

      await tekan(t, find.byTooltip('Akun dan tampilan').first);
      await tekan(t, find.text('Lihat sebagai Karyawan'));
      expect(find.text('6'), findsWidgets);
      expect(find.text('Disetujui'), findsWidgets);
    });

    for (final (nama, ukuran, huruf) in [
      ('HP kecil', const Size(320, 568), 1.0),
      ('huruf besar', const Size(375, 667), 1.6),
      ('mendatar', const Size(844, 390), 1.0),
      ('tablet', const Size(1024, 1366), 1.0),
    ]) {
      testWidgets('tidak ada isi yang terpotong: $nama', (t) async {
        await buka(t, ukuran: ukuran, huruf: huruf);
        await tekan(t, find.text('Daftar akun'));
        await tekan(t, find.widgetWithText(OutlinedButton, 'Karyawan'));
        for (final tujuan in ['Ajukan', 'Kalender', 'Status']) {
          await tekan(t, find.text(tujuan).last);
        }
        await tekan(t, find.byTooltip('Akun dan tampilan').last);
        await tekan(t, find.text('Lihat sebagai HRD'));
        for (final tujuan in ['Karyawan', 'Kalender']) {
          await tekan(t, find.text(tujuan).last);
        }
      });
    }
  });
}
