# Tanggal Merah

Aplikasi pengajuan cuti karyawan yang dibuat dengan Flutter dan Firebase. Karyawan memilih hari cuti di kalender, HRD memberi cap setuju atau tolak, dan sisa cuti terhitung sendiri.

Tampilannya meniru kalender sobek di dinding rumah: angka besar, tanggal merah, dan lembar yang benar-benar bisa disobek. Di belakangnya ada teluk dengan gunung dan perahu, tempat yang dituju saat cuti.

| Masuk | Beranda karyawan | Cap dari HRD | Mode malam |
| --- | --- | --- | --- |
| ![Halaman masuk dengan kalender sobek](docs/tangkapan-layar/masuk.jpg) | ![Beranda dengan sisa cuti 8 hari](docs/tangkapan-layar/beranda.jpg) | ![Lembar permintaan dicap disetujui](docs/tangkapan-layar/cap.jpg) | ![Beranda di malam hari](docs/tangkapan-layar/malam-beranda.jpg) |

## Yang bisa dilakukan

### Karyawan

- **Melihat sisa cuti** di kalender sobek. Lembar teratas bisa ditarik atau diketuk untuk mulai mengajukan.
- **Mencari hari kejepit.** Aplikasi mencari hari kerja yang diapit hari libur, misalnya cuti 4 Januari 2027 untuk libur lima hari.
- **Mengajukan cuti** dengan mengetuk hari pertama dan hari terakhir. Sisa cuti setelah disetujui langsung terlihat, dan pengajuan yang melebihi jatah tidak bisa dikirim.
- **Memantau status** lewat cap Menunggu, Disetujui, atau Ditolak.
- **Melihat kalender libur nasional** beserta cuti bersama.

| Hari kejepit | Pilih hari | Isi keterangan | Status |
| --- | --- | --- | --- |
| ![Saran hari kejepit](docs/tangkapan-layar/hari-kejepit.jpg) | ![Memilih hari di kalender](docs/tangkapan-layar/pilih-hari.jpg) | ![Ringkasan dan keterangan](docs/tangkapan-layar/ajukan.jpg) | ![Status menunggu](docs/tangkapan-layar/status.jpg) |

### HRD

- **Menjawab permintaan** satu per satu dari tumpukan. Setiap lembar menampilkan alasan, sisa cuti, dan rekan lain yang cuti di hari yang sama.
- **Mencari karyawan** dan melihat jatah serta pengajuan terakhirnya.
- **Melihat siapa yang cuti** pada tanggal tertentu.

| Permintaan | Karyawan | Kalender | Malam |
| --- | --- | --- | --- |
| ![Tumpukan permintaan cuti](docs/tangkapan-layar/hrd.jpg) | ![Daftar karyawan](docs/tangkapan-layar/karyawan.jpg) | ![Kalender HRD](docs/tangkapan-layar/kalender.jpg) | ![Permintaan di malam hari](docs/tangkapan-layar/malam-hrd.jpg) |

Suasana siang dan malam mengikuti jam. Pilihannya bisa dikunci lewat tombol inisial di kanan atas.

## Menjalankan

Butuh Flutter 3.44 atau lebih baru. Proyek ini diuji dengan Flutter 3.50.4.

```bash
git clone https://github.com/MochamadOneSopyan/FlutterFinalProject.git
cd FlutterFinalProject
flutter pub get
```

Mencoba tanpa akun dan tanpa Firebase, dengan data contoh:

```bash
flutter run --dart-define=SIMULASI=true
```

Menjalankan dengan Firebase:

```bash
flutter run
```

Tombol **Coba tanpa akun** di halaman masuk juga membuka simulasi. Data simulasi hanya ada di memori dan hilang saat aplikasi ditutup.

Menjalankan tes:

```bash
flutter test
```

## Firebase

Pengaturan proyek Firebase ada di `lib/firebase_options.dart`. Untuk memakai proyek Firebase sendiri, jalankan `flutterfire configure`, lalu aktifkan masuk dengan email dan kata sandi serta Cloud Firestore.

Setiap akun adalah satu dokumen di koleksi `users`:

| Kolom | Isi |
| --- | --- |
| `name`, `email` | Identitas akun |
| `role` | `Karyawan` atau `HRD` |
| `jumlahCuti` | Sisa cuti, mulai dari 12 |
| `tanggalawal`, `tanggalakhir` | Hari pertama dan terakhir cuti, sebagai teks |
| `keterangan` | Alasan cuti |
| `status` | Kosong, `Pending`, `Approved`, atau `Rejected` |

Beberapa hal yang perlu diketahui:

- Satu akun hanya menyimpan satu pengajuan. Pengajuan baru menggantikan yang lama.
- Lama cuti dihitung dalam hari kalender, jadi akhir pekan ikut memotong jatah.
- Siapa pun bisa memilih peran HRD saat mendaftar. Sebelum dipakai sungguhan, batasi hal ini di aturan Firestore.

## Hari libur

Libur nasional dan cuti bersama 2026 dan 2027 tersimpan di `lib/data/libur.dart`, mengikuti SKB 3 Menteri ([2026](https://www.setneg.go.id/baca/index/inilah_skb_3_menteri_libur_nasional_dan_cuti_bersama_2026), [2027](https://setneg.go.id/baca/index/inilah_skb_3_menteri_libur_nasional_dan_cuti_bersama_2027)). Tahun lain diambil dari [api-harilibur](https://api-harilibur.vercel.app/api) kalau tersedia.

## Susunan kode

```
lib/
  main.dart            titik masuk, memilih Firebase atau simulasi
  aplikasi.dart        tema dan pemilihan halaman menurut akun
  kendali.dart         keadaan bersama: layanan, hari libur, suasana
  data/                akun, tanggal, hari libur, layanan Firebase dan simulasi
  halaman/             masuk, karyawan, ajukan, status, kalender, hrd
  tampilan/            pemandangan, kalender sobek, stempel, pesawat kertas
```

Semua gambar digambar langsung dengan `CustomPainter`, tanpa berkas gambar. Animasi berhenti kalau pengaturan kurangi gerakan di HP aktif.

## Huruf

[Alfa Slab One](https://fonts.google.com/specimen/Alfa+Slab+One) dan [Plus Jakarta Sans](https://fonts.google.com/specimen/Plus+Jakarta+Sans), keduanya berlisensi SIL Open Font License. Salinan lisensinya ada di `assets/fonts/`.
