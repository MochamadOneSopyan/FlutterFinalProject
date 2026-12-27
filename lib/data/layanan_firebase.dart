import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';

import '../firebase_options.dart';
import 'akun.dart';
import 'layanan.dart';
import 'tanggal.dart';

class LayananFirebase implements LayananCuti {
  Future<void>? _siap;
  bool _sedangDaftar = false;

  @override
  bool get simulasi => false;

  CollectionReference<Map<String, dynamic>> get _users =>
      FirebaseFirestore.instance.collection('users');

  Future<void> _siapkan() async {
    try {
      await (_siap ??= Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform));
    } catch (_) {
      _siap = null;
      throw const GalatCuti('Tidak bisa terhubung ke Firebase. Periksa internetmu.');
    }
  }

  @override
  Stream<Sesi> sesi() {
    late final StreamController<Sesi> keluaran;
    StreamSubscription<User?>? pantauAuth;
    StreamSubscription<DocumentSnapshot<Map<String, dynamic>>>? pantauDokumen;

    Future<void> mulai() async {
      try {
        await _siapkan();
      } on GalatCuti {
        if (!keluaran.isClosed) keluaran.add(const SesiKeluar());
        return;
      }
      if (keluaran.isClosed) return;
      pantauAuth = FirebaseAuth.instance.authStateChanges().listen((user) async {
        await pantauDokumen?.cancel();
        if (user == null) {
          keluaran.add(const SesiKeluar());
          return;
        }
        pantauDokumen = _users.doc(user.uid).snapshots().listen((dok) {
          final data = dok.data();
          if (data != null) {
            keluaran.add(SesiMasuk(Akun.dariData(dok.id, data)));
          } else if (!_sedangDaftar) {
            keluaran.add(const SesiTanpaData('Data akun ini tidak ditemukan.'));
          }
        }, onError: (_) => keluaran.add(const SesiTanpaData('Data akun ini tidak bisa dibuka.')));
      });
    }

    keluaran = StreamController<Sesi>(
      onListen: mulai,
      onCancel: () async {
        await pantauDokumen?.cancel();
        await pantauAuth?.cancel();
        await keluaran.close();
      },
    );
    return keluaran.stream;
  }

  @override
  Stream<List<Akun>> semuaKaryawan() => _users
      .where('role', isEqualTo: Peran.karyawan.kode)
      .snapshots()
      .map((s) => [for (final d in s.docs) Akun.dariData(d.id, d.data())]);

  @override
  Future<void> masuk(String email, String sandi) => _auth(
        () => FirebaseAuth.instance.signInWithEmailAndPassword(email: email, password: sandi),
      );

  @override
  Future<void> daftar(String nama, String email, String sandi, Peran peran) async {
    _sedangDaftar = true;
    try {
      await _auth(() async {
        final hasil = await FirebaseAuth.instance
            .createUserWithEmailAndPassword(email: email, password: sandi);
        final sekarang = hariIni().toString();
        await _users.doc(hasil.user!.uid).set({
          'name': nama,
          'email': email,
          'role': peran.kode,
          'tanggalawal': sekarang,
          'tanggalakhir': sekarang,
          'keterangan': '',
          'jumlahCuti': jatahCuti,
          'status': StatusCuti.belumAda.kode,
        });
      });
    } finally {
      _sedangDaftar = false;
    }
  }

  @override
  Future<void> lupaSandi(String email) =>
      _auth(() => FirebaseAuth.instance.sendPasswordResetEmail(email: email));

  @override
  Future<void> keluar() => FirebaseAuth.instance.signOut();

  @override
  Future<void> ajukan(Akun akun, DateTime mulai, DateTime selesai, String keterangan) => _simpan(
        () => _users.doc(akun.id).update({
          'tanggalawal': mulai.toString(),
          'tanggalakhir': selesai.toString(),
          'keterangan': keterangan,
          'status': StatusCuti.menunggu.kode,
        }),
      );

  @override
  Future<void> setujui(Akun dilihat) => _putuskan(dilihat, setuju: true);

  @override
  Future<void> tolak(Akun dilihat) => _putuskan(dilihat, setuju: false);

  Future<void> _putuskan(Akun dilihat, {required bool setuju}) => _simpan(
        () => FirebaseFirestore.instance.runTransaction((trx) async {
          final dok = await trx.get(_users.doc(dilihat.id));
          final data = dok.data();
          if (data == null) throw const GalatCuti('Karyawan ini sudah tidak terdaftar.');
          final terbaru = Akun.dariData(dok.id, data);
          periksaKeputusan(dilihat, terbaru, setuju: setuju);
          trx.update(dok.reference, {
            'status': (setuju ? StatusCuti.disetujui : StatusCuti.ditolak).kode,
            if (setuju) 'jumlahCuti': terbaru.sisaCuti - terbaru.lama,
          });
        }),
      );

  Future<void> _simpan(Future<void> Function() kerja) async {
    try {
      await kerja();
    } on GalatCuti {
      rethrow;
    } on FirebaseException catch (e) {
      throw GalatCuti(e.code == 'permission-denied'
          ? 'Akun ini tidak punya izin untuk menyimpan.'
          : 'Belum tersimpan. Periksa internetmu lalu coba lagi.');
    }
  }

  Future<void> _auth(Future<void> Function() kerja) async {
    await _siapkan();
    try {
      await kerja();
    } on FirebaseAuthException catch (e) {
      throw GalatCuti(switch (e.code) {
        'user-not-found' ||
        'wrong-password' ||
        'invalid-credential' =>
          'Email atau kata sandi salah.',
        'invalid-email' => 'Alamat email tidak valid.',
        'email-already-in-use' => 'Email ini sudah terdaftar. Masuk saja dengan email itu.',
        'weak-password' => 'Kata sandi terlalu mudah ditebak.',
        'too-many-requests' => 'Terlalu banyak percobaan. Tunggu sebentar lalu coba lagi.',
        'network-request-failed' => 'Tidak ada internet. Periksa sambunganmu.',
        _ => 'Belum berhasil. Coba lagi sebentar lagi.',
      });
    } on FirebaseException {
      throw const GalatCuti('Belum tersimpan. Periksa internetmu lalu coba lagi.');
    }
  }
}
