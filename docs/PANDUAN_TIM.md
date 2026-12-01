# Panduan Kerja Tim dengan AI Agent

## Persiapan (ketua tim, sekali saja)

1. Commit awal di folder `smartcanteen`:
   ```
   git add .
   git commit -m "Setup awal proyek Flutter"
   ```
2. Buat repository **private** di GitHub, lalu:
   ```
   git remote add origin <URL-repo>
   git push -u origin main
   ```
3. Tambahkan anggota sebagai collaborator.

## Langkah setiap orang

1. `git clone <URL-repo>`, lalu `flutter pub get`.
2. `flutter test` untuk memastikan kondisi awal lulus.
3. Buat branch (nama ada di bagian masing-masing): `git checkout -b <branch>`.
4. Buka AI Agent di folder proyek, lalu kirim **Prompt Awal**.
5. Kirim prompt tahap 1, periksa hasilnya, baru lanjut ke tahap berikutnya.
6. Setelah tiap tahap: `flutter run`, coba sendiri, lalu commit.
7. Kirim **Prompt Penutup**, push, dan buat Pull Request ke `main`.

Jangan kirim semua tahap sekaligus. Hasil yang kecil lebih mudah diperiksa.

## Prompt Awal (semua orang)

Ganti `[N]` dengan nomor kalian.

```
Saya Orang [N] di proyek ini. Baca AGENTS.md, README.md, dan file milik Orang [N]
beserta kontrak yang saya pakai. Baca juga kode Kotlin terkait di referensi_kotlin/.
Jangan menulis kode dulu. Jelaskan: apa tugas saya, file apa yang akan diubah,
apa yang sudah tersedia, dan hal apa yang belum jelas.
```

---

## Orang 1: Kelola Menu

Branch: `fitur/kelola-menu`

**Tahap 1: logika dan tes**
```
Kerjakan MerchantMenuController. Acuan: referensi_kotlin/ui/merchant/MerchantViewModel.kt
dan ui/merchant/components/AddEditMenuDialog.kt.
Isi: pencarian nama/kategori, filter stok (Semua, Tersedia, Habis), tambah dan ubah menu,
hapus dengan Get.dialog konfirmasi, tambah/kurangi stok (tidak boleh di bawah 0),
dan switch ketersediaan. Validasi: nama wajib, harga > 0, stok >= 0.
Semua perubahan data lewat MenuDataController. Menu baru memakai id 'menu_<milidetik>'
dan createdAt milidetik sekarang.
Buat test/menu_service_test.dart (create/read, update, delete) mengikuti pola
test/core_test.dart.
```

**Tahap 2: tampilan**
```
Buat MerchantMenuTab: daftar menu dengan ListView.builder, kolom cari, filter stok,
kartu menu (foto, nama, harga, stok, tombol +/-, switch, edit, hapus), empty state,
dan form tambah/ubah berupa dialog dengan Form dan validator.
Form berisi nama, harga, stok, kategori (dropdown: Breakfast, Lunch, Snacks, Drinks),
deskripsi, dan URL foto opsional.
```

**Tahap 3: quick stock**
```
Isi QuickStockSection: daftar ringkas menu untuk menambah/mengurangi stok dengan cepat.
Widget ini tampil di dalam tab pesanan yang bisa di-scroll, jadi batasi tingginya.
Jangan ubah merchant_orders_tab.dart.
```

**Cek manual:** tambah, ubah, dan hapus menu, tutup aplikasi, buka lagi, data harus tetap sama.

---

## Orang 2: Katalog dan Keranjang

Branch: `fitur/katalog`

**Tahap 1: logika dan tes**
```
Kerjakan CatalogController dan lengkapi CartController. Acuan:
referensi_kotlin/ui/menu/MenuViewModel.kt.
CatalogController: kata kunci (nama dan deskripsi), kategori (All, Hot, Breakfast, Lunch,
Snacks, Drinks), dan daftar hasil filter dari MenuDataController.menus.
Menu dengan isActive false atau stok 0 tampil sebagai habis dan tidak bisa ditambahkan.
Jangan ubah nama method CartController yang sudah ada karena dipakai orang lain.
Buat test/cart_controller_test.dart: total jumlah dan harga, batas stok, kurangi sampai hilang.
```

**Tahap 2: tampilan**
```
Buat CatalogView mengikuti referensi_kotlin/ui/menu/: header sapaan dengan nama dari
RoleController.currentUser, kolom cari, baris kategori (ChoiceChip), kartu menu dengan
badge Hot dan stok, tombol tambah/kurang, empty state dengan tombol Reset Filter.
Tampilkan ringkasan keranjang (jumlah, total, tombol Checkout ke AppRoutes.checkout)
hanya saat keranjang tidak kosong. Bila stok mentok, tampilkan Get.snackbar.
BuyerBottomNav tetap dipakai dengan currentIndex 0.
```

**Cek manual:** cari menu, ganti kategori, tambah melebihi stok, lalu buka Checkout.

---

## Orang 3: Checkout dan Proses Pesanan

Branch: `fitur/checkout`

**Tahap 1: logika checkout dan tes**
```
Kerjakan CheckoutController. Acuan: fungsi createOrder dan updateOrderStatus di
referensi_kotlin/data/repository/FakeCanteenRepository.kt.
Pisahkan logika buatPesanan() dari navigasi dan snackbar supaya bisa dites.
Aturan: keranjang tidak boleh kosong; cek ulang tiap menu lewat
MenuDataController.getById (bisa sudah dihapus, nonaktif, atau stok kurang);
pakai harga terbaru dari data menu; potong stok; estimasi = 10 + 5 x jumlah pesanan
berstatus menungguKonfirmasi atau diproses; queueNumber 'A-<urutan 3 digit>' yang
tetap berlanjut setelah aplikasi ditutup; pembeli dari RoleController.currentUser;
kosongkan keranjang setelah berhasil.
Buat test/order_test.dart: buat pesanan memotong stok, stok kurang ditolak,
tolak pesanan mengembalikan stok.
```

**Tahap 2: halaman checkout**
```
Buat CheckoutView: rincian item, total, pilihan QRIS atau Tunai, tombol
"Bayar & Buat Pesanan". Setelah berhasil, pindah dengan
Get.offNamed(AppRoutes.tracking, arguments: order.id).
```

**Tahap 3: pesanan penjual**
```
Kerjakan MerchantOrderController dan MerchantOrdersTab. Acuan:
referensi_kotlin/ui/merchant/.
Isi: jumlah pesanan aktif, omset (semua pesanan selain ditolak), filter Baru, Diproses,
Siap, Selesai, Semua, kartu pesanan, dan aksi Tolak, Verifikasi & Proses,
Tandai Siap Diambil, Selesaikan sesuai status. Tolak mengembalikan stok, hanya sekali.
Notifikasi dibuat dari data nyata (pesanan baru dan stok menipis), bukan teks statis.
QuickStockSection tetap dipasang. Seluruh tab harus bisa di-scroll.
```

**Cek manual:** buat pesanan sebagai mahasiswa, proses sebagai penjual, tolak satu pesanan, cek stoknya.

---

## Orang 4: Status, Riwayat, dan Profil

Branch: `fitur/status`

**Tahap 1: logika dan tes**
```
Kerjakan OrderStatusController dan HistoryController.
Sumber data: OrderDataController.orders, difilter buyerId == RoleController.currentUser.id.
Pesanan aktif untuk My Orders; selesai atau ditolak untuk Riwayat.
Tracking membaca id dari Get.arguments. Jangan membuat simulasi status otomatis:
status hanya berubah dari aksi penjual.
Pesan Lagi: ambil menu terbaru lewat MenuDataController.getById, tambahkan ke
CartController sebanyak qty, lewati yang habis atau sudah dihapus dan beri tahu pengguna,
lalu buka AppRoutes.catalog.
Buat test/order_status_test.dart untuk filter aktif, riwayat, dan filter pembeli.
```

**Tahap 2: halaman pesanan**
```
Buat MyOrdersView, TrackingView, dan HistoryView mengikuti
referensi_kotlin/ui/orders/, ui/tracking/, dan ui/history/. Sertakan empty state.
TrackingView menampilkan nomor antrean, estimasi, item, dan timeline status,
termasuk tampilan untuk pesanan ditolak, dan tidak error bila pesanan tidak ditemukan.
```

**Tahap 3: peran dan profil**
```
Rapikan RoleView, ProfileView (data akun dan dialog FAQ), MerchantProfileTab
(info toko dan statistik hari ini), dan BuyerBottomNav. Acuan:
referensi_kotlin/ui/auth/, ui/profile/, dan MerchantProfileSection.
```

**Cek manual:** buat pesanan, lihat di My Orders, ubah statusnya sebagai penjual, pastikan pindah ke Riwayat.

Data awal tidak punya pesanan aktif milik Yoga, jadi My Orders kosong sampai ada checkout.

---

## Prompt Penutup (semua orang)

```
Periksa ulang pekerjaan di branch ini terhadap AGENTS.md. Cari bug, pelanggaran MVC,
dan file di luar bagian saya yang ikut berubah. Jalankan flutter analyze dan flutter test.
Lalu jelaskan alur fitur saya dari View sampai Hive, dan beri 5 pertanyaan yang mungkin
ditanyakan dosen beserta jawabannya.
```

## Kalau ada masalah

```
Muncul error berikut: [tempel error lengkap]. Langkah sampai muncul: [tulis langkahnya].
Cari penyebabnya dulu dan jelaskan sebelum mengubah kode. Jangan menghapus tes
atau mengubah file bersama untuk menghilangkan error.
```

## Penggabungan

1. Gabungkan Pull Request **satu per satu**. Disarankan urutan 1, 2, 3, 4.
2. Setelah ada yang digabung, anggota lain menjalankan `git pull origin main` di branch masing-masing, lalu `flutter test`.
3. Setelah semua masuk, coba alur lengkap bersama: kelola menu → pesan → proses → riwayat.
