# PawStay: Sistem Informasi Penitipan Hewan

Proyek kelompok mata kuliah Basis Data (RL315). Studi kasus penitipan hewan peliharaan (kucing dan anjing) dengan 13 tabel, dirancang sampai 3NF.

## Teknologi
- MySQL 8.x (Laragon)
- Visual Studio Code / Antigravity, Git, GitHub
- Format file: `.sql`

## Struktur folder

```
PawStay/
├── database/
│   ├── 01_create_database.sql      (Haykal)
│   ├── 02_create_tables.sql        (Haykal)
│   └── 03_insert_dummy.sql         (Haykal)
├── function/
│   └── hitung_total_biaya.sql      (Haykal)
├── subquery/
│   └── demo_subquery.sql           (Haykal)
├── view/
│   └── laporan_view.sql            (Haykal)
├── trigger/
│   └── status_kandang.sql          (Fadhil)
├── procedure/
│   ├── fadhil/
│   │   ├── booking.sql             (Fadhil)
│   │   ├── checkin.sql             (Fadhil)
│   │   └── demo_looping.sql        (Fadhil)
│   └── luthfi/
│       ├── checkout.sql            (Luthfi)
│       ├── pemeriksaan.sql         (Luthfi)
│       └── perawatan_harian.sql    (Luthfi)
├── transaction/
│   └── pembayaran.sql              (Luthfi)
└── README.md
```

## Cara menjalankan

Pastikan MySQL di Laragon sudah menyala (Start All), lalu dari folder `PawStay` jalankan **berurutan**:

```
mysql -u root -e "source database/01_create_database.sql"
mysql -u root -e "source database/02_create_tables.sql"
mysql -u root -e "source database/03_insert_dummy.sql"
mysql -u root -e "source function/hitung_total_biaya.sql"
mysql -u root -e "source subquery/demo_subquery.sql"
mysql -u root -e "source view/laporan_view.sql"
mysql -u root -e "source trigger/status_kandang.sql"
mysql -u root -e "source procedure/fadhil/booking.sql"
mysql -u root -e "source procedure/fadhil/checkin.sql"
mysql -u root -e "source procedure/fadhil/demo_looping.sql"
mysql -u root -e "source procedure/luthfi/checkout.sql"
mysql -u root -e "source procedure/luthfi/pemeriksaan.sql"
mysql -u root -e "source procedure/luthfi/perawatan_harian.sql"
mysql -u root -e "source transaction/pembayaran.sql"
```

Contoh pengujian procedure dan transaction (jalankan di MySQL setelah semua script di atas terpasang):

```sql
USE pawstay;

-- Bagian Fadhil
CALL tambah_booking(1, 7, '2026-12-20', '2026-12-23');
CALL checkin_booking(9, 1);
CALL rekap_ketersediaan_kandang();
CALL simulasi_jadwal_menginap(6);

-- Bagian Luthfi
CALL checkout_booking(6, 1);
CALL tambah_pemeriksaan(8, 1, '2026-12-08', 'Sehat, nafsu makan baik');
CALL catat_perawatan_harian(7, 2, '2026-12-09', 'Sehat', 'Makan 2x, bermain aktif');
CALL bayar_booking(5, 'Transfer', @total_bayar);
SELECT @total_bayar AS total_bayar;
```

Untuk mengulang dari awal (data kembali ke kondisi dummy), jalankan lagi mulai dari `02_create_tables.sql` sampai `transaction/pembayaran.sql` (karena `DROP TABLE` di `02_create_tables.sql` juga menghapus trigger pada tabel `booking`).

## Kesepakatan bersama

**Nilai kolom status** (dipakai oleh semua script, mohon konsisten):

| Kolom | Nilai |
|---|---|
| `booking.status_booking` | `Dipesan`, `Check-in`, `Selesai`, `Batal` |
| `kandang.status` | `Tersedia`, `Terisi`, `Perawatan` |
| `pembayaran.status_bayar` | `Lunas`, `Belum Lunas` |
| `pembayaran.metode_bayar` (di data dummy) | `Tunai`, `Transfer`, `E-Wallet` |

**Aturan biaya** (function `hitungTotalBiaya`):
- total = (tarif kandang x lama menginap) + total layanan tambahan
- lama menginap = `tgl_keluar - tgl_masuk`, minimal dihitung 1 hari
- hasil `NULL` kalau `id_booking` tidak ditemukan

**Aturan lain:**
- Info makan hewan dicatat di kolom `perawatan_harian.catatan`.
- Struktur 13 tabel tidak diubah tanpa diskusi bersama.
- Semua tabel memakai `InnoDB`.
- Penulisan SQL: tidak memakai alias tabel. Selalu tulis nama tabel lengkap (misalnya `booking.id_hewan`, bukan `b.id_hewan`). Alias kolom dengan `AS` hanya dipakai untuk memberi nama hasil hitungan (misalnya `AS total_biaya`). Aturan ini berlaku untuk semua anggota.
- Pembayaran hanya bisa untuk booking berstatus `Selesai` (sudah check-out). Check-out, pemeriksaan, dan perawatan harian hanya untuk booking berstatus `Check-in`.

## Catatan integrasi untuk Fadhil dan Luthfi

- **Pembayaran:** pakai `hitungTotalBiaya(id_booking)` untuk menentukan jumlah. Jangan hitung ulang di transaction. Tabel `pembayaran` memakai `id_booking` sebagai PK, jadi satu booking hanya boleh punya satu record pembayaran.
- **Data dummy untuk pengujian:**
  - Booking 6, 7, 8: berstatus `Check-in` (kandang K01, K04, K06 berstatus `Terisi`).
  - Booking 9, 10, 11: berstatus `Dipesan`, belum check-in.
  - Booking 5: `Selesai` tapi belum punya record pembayaran.
  - Booking 6 menempati K01 tanggal 2026-12-06 sampai 2026-12-10, bisa dipakai untuk menguji penolakan booking yang bentrok.
  - Kandang K03 berstatus `Perawatan` (tidak boleh berubah otomatis menjadi `Tersedia`).
- **Booking:** `id_petugas_checkin`, `id_petugas_checkout`, `waktu_checkin`, dan `waktu_checkout` boleh `NULL` sampai prosesnya dilakukan.
- **Tanggal acuan** data dummy: hari ini = 2026-12-08.

## Pembagian tugas

| Anggota | Bagian | Status |
|---|---|---|
| Haykal | Database, 13 tabel, data dummy, function biaya, subquery, 3 view laporan | Selesai |
| Fadhil | Procedure booking dan check-in, conditional, trigger status kandang, looping | Selesai (sudah diuji) |
| Luthfi | Procedure check-out, pemeriksaan, perawatan harian, transaction pembayaran | Selesai (sudah diuji) |

## Pemetaan 20 kebutuhan sistem

| No | Kebutuhan | Dukungan |
|---|---|---|
| 1-7 | Data pemilik, hewan, kandang, status kandang, petugas, dokter | Tabel dan data dummy |
| 8 | Pencatatan pemesanan | Procedure (Fadhil) |
| 9 | Cegah kandang dipesan ganda | Conditional (Fadhil) |
| 10 | Check-in | Procedure (Fadhil) |
| 11 | Check-out | Procedure (Luthfi) |
| 12 | Status kandang otomatis | Trigger (Fadhil) |
| 13-14 | Layanan tambahan | Tabel `layanan`, `detail_layanan` |
| 15 | Riwayat vaksinasi | Tabel `vaksinasi`, subquery |
| 16 | Pemeriksaan kesehatan | Procedure (Luthfi) |
| 17 | Perawatan harian | Procedure (Luthfi) |
| 18 | Total biaya | Function `hitungTotalBiaya` |
| 19 | Pembayaran | Transaction (Luthfi) |
| 20 | Laporan | 3 View |
