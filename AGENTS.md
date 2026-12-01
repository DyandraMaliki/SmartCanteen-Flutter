# Aturan untuk AI Agent

Proyek: migrasi SmartCanteen dari Kotlin/Compose ke Flutter. Dikerjakan 4 orang, tiap orang satu fitur. Baca `README.md` sebelum menulis kode.

## Batasan teknis
- Hive, GetX, dan MVC saja. Package: `get`, `hive`, `hive_flutter`. Jangan menambah package.
- Tanpa login, tanpa server, tanpa code generator. TypeAdapter ditulis manual.
- State memakai `.obs` dan `Obx`. Halaman memakai `GetView<T>` bila punya satu controller utama.
- View tidak boleh mengimpor Hive atau `services/`. Alurnya View → Controller → Service.
- Controller tidak berisi widget besar. Dialog konfirmasi dan snackbar boleh (`Get.dialog`, `Get.snackbar`).
- Menutup halaman atau dialog memakai `tutup()` dari `utils/helpers.dart`, bukan `Get.back()`.
- `Image.network` wajib memakai `errorBuilder`.
- Warna dari `AppColors`, format uang dengan `formatRupiah`.
- Teks tampilan dalam bahasa Indonesia.

## Batas kerja
- Hanya ubah file milik orang yang meminta (tabel di `README.md`).
- Jangan ubah `models/`, `main.dart`, `routes/`, `bindings/initial_binding.dart`, atau `utils/`. Kalau memang perlu, jelaskan alasannya dan tunggu persetujuan.
- `referensi_kotlin/` hanya untuk dibaca, sebagai acuan fitur dan tampilan.
- Jangan commit atau push tanpa diminta.

## Selesai berarti
- `flutter analyze` tanpa masalah dan `flutter test` lulus. Tampilkan hasilnya.
- Sebutkan apa yang belum dikerjakan atau belum dicoba.
- Jelaskan kode yang dibuat dengan bahasa sederhana, karena pemiliknya harus bisa mempresentasikannya.
