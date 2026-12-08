-- =====================================================
-- PawStay - 03_insert_dummy.sql
-- Fungsi : Mengisi data dummy ke 13 tabel
-- Catatan: Jalankan SETELAH 02_create_tables.sql.
--          Kalau mau mengulang, jalankan 02 lagi dulu
--          (tabel dikosongkan), baru jalankan 03 ini.
-- Tanggal acuan data: "hari ini" = 2026-12-08
-- =====================================================

USE pawstay;

-- ---------- 1. pemilik (6) ----------
INSERT INTO pemilik (id_pemilik, nama_pemilik, no_hp, alamat, email) VALUES
(1, 'Rina Putri',      '081234567801', 'Jl. Melati No. 5, Bandung',       'rina.putri@mail.com'),
(2, 'Budi Santoso',    '081234567802', 'Jl. Dago No. 21, Bandung',        'budi.santoso@mail.com'),
(3, 'Siti Rahmawati',  '081234567803', 'Jl. Cihampelas No. 10, Bandung',  'siti.rahma@mail.com'),
(4, 'Andi Pratama',    '081234567804', 'Jl. Setiabudi No. 77, Bandung',   'andi.pratama@mail.com'),
(5, 'Dewi Lestari',    '081234567805', 'Jl. Buah Batu No. 12, Bandung',   'dewi.lestari@mail.com'),
(6, 'Hendra Wijaya',   '081234567806', 'Jl. Riau No. 3, Bandung',         'hendra.w@mail.com');

-- ---------- 2. hewan (9) ----------
INSERT INTO hewan (id_hewan, id_pemilik, nama_hewan, jenis_hewan, ras, umur_tahun, berat_kg, jenis_kelamin) VALUES
(1, 1, 'Mochi', 'Kucing', 'Persia',            2,  4.50, 'Betina'),
(2, 1, 'Luna',  'Kucing', 'Anggora',           1,  3.80, 'Betina'),
(3, 2, 'Rocky', 'Anjing', 'Golden Retriever',  3, 28.00, 'Jantan'),
(4, 3, 'Milo',  'Kucing', 'Domestik',          4,  4.20, 'Jantan'),
(5, 3, 'Bella', 'Anjing', 'Poodle',            2,  6.50, 'Betina'),
(6, 4, 'Max',   'Anjing', 'Husky',             5, 22.50, 'Jantan'),
(7, 5, 'Oreo',  'Kucing', 'Domestik',          1,  3.20, 'Jantan'),
(8, 5, 'Coco',  'Anjing', 'Pomeranian',        3,  3.80, 'Betina'),
(9, 6, 'Simba', 'Kucing', 'Maine Coon',        2,  6.80, 'Jantan');

-- ---------- 3. tipe_kandang (3) ----------
INSERT INTO tipe_kandang (id_tipe, nama_tipe, ukuran, tarif_per_hari) VALUES
(1, 'Kecil',  '60x60x60 cm',    50000),
(2, 'Sedang', '80x80x80 cm',    75000),
(3, 'Besar',  '120x100x100 cm', 100000);

-- ---------- 4. kandang (8) ----------
-- Status sesuai booking: Terisi hanya untuk kandang yang sedang
-- dipakai booking berstatus Check-in (K01, K04, K06).
INSERT INTO kandang (id_kandang, nomor_kandang, id_tipe, status) VALUES
(1, 'K01', 1, 'Terisi'),
(2, 'K02', 1, 'Tersedia'),
(3, 'K03', 1, 'Perawatan'),
(4, 'K04', 2, 'Terisi'),
(5, 'K05', 2, 'Tersedia'),
(6, 'K06', 3, 'Terisi'),
(7, 'K07', 3, 'Tersedia'),
(8, 'K08', 3, 'Tersedia');

-- ---------- 5. petugas (3) ----------
INSERT INTO petugas (id_petugas, nama_petugas, jabatan, no_hp) VALUES
(1, 'Dewi Anggraini', 'Perawat Hewan',  '082111222301'),
(2, 'Agus Setiawan',  'Perawat Hewan',  '082111222302'),
(3, 'Rudi Hartono',   'Kepala Perawat', '082111222303');

-- ---------- 6. dokter (2) ----------
INSERT INTO dokter (id_dokter, nama_dokter, no_izin_praktik) VALUES
(1, 'drh. Anton Wijaya',   'SIPDH-2021-001'),
(2, 'drh. Sari Dewanti',   'SIPDH-2022-014');

-- ---------- 7. layanan (5) ----------
INSERT INTO layanan (id_layanan, nama_layanan, harga) VALUES
(1, 'Grooming',          75000),
(2, 'Vaksin',            120000),
(3, 'Antar-Jemput',      50000),
(4, 'Potong Kuku',       25000),
(5, 'Makanan Premium',   20000);

-- ---------- 8. booking (12) ----------
-- Variasi status:
--   Selesai  : 1, 2, 3, 4, 5
--   Check-in : 6, 7, 8   (sedang menginap)
--   Dipesan  : 9, 10, 11 (belum check-in)
--   Batal    : 12
-- Tidak ada booking aktif yang tanggalnya bentrok pada kandang yang sama.
INSERT INTO booking (id_booking, id_hewan, id_kandang, tgl_booking, tgl_masuk, tgl_keluar,
                     id_petugas_checkin, id_petugas_checkout, waktu_checkin, waktu_checkout, status_booking) VALUES
(1,  1, 1, '2026-11-25', '2026-12-01', '2026-12-04', 1, 2, '2026-12-01 09:00:00', '2026-12-04 16:00:00', 'Selesai'),
(2,  3, 6, '2026-11-26', '2026-12-02', '2026-12-05', 2, 1, '2026-12-02 10:00:00', '2026-12-05 15:30:00', 'Selesai'),
(3,  4, 2, '2026-11-10', '2026-11-15', '2026-11-18', 1, 1, '2026-11-15 09:30:00', '2026-11-18 14:00:00', 'Selesai'),
(4,  5, 4, '2026-11-20', '2026-11-22', '2026-11-27', 2, 2, '2026-11-22 10:15:00', '2026-11-27 16:30:00', 'Selesai'),
(5,  6, 7, '2026-11-28', '2026-11-30', '2026-12-03', 3, 3, '2026-11-30 11:00:00', '2026-12-03 15:00:00', 'Selesai'),
(6,  2, 1, '2026-12-03', '2026-12-06', '2026-12-10', 1, NULL, '2026-12-06 10:00:00', NULL, 'Check-in'),
(7,  8, 4, '2026-12-04', '2026-12-07', '2026-12-12', 2, NULL, '2026-12-07 14:00:00', NULL, 'Check-in'),
(8,  6, 6, '2026-12-04', '2026-12-07', '2026-12-11', 3, NULL, '2026-12-07 11:00:00', NULL, 'Check-in'),
(9,  1, 2, '2026-12-05', '2026-12-15', '2026-12-18', NULL, NULL, NULL, NULL, 'Dipesan'),
(10, 5, 5, '2026-12-06', '2026-12-20', '2026-12-27', NULL, NULL, NULL, NULL, 'Dipesan'),
(11, 3, 7, '2026-12-07', '2026-12-24', '2026-12-30', NULL, NULL, NULL, NULL, 'Dipesan'),
(12, 7, 3, '2026-11-28', '2026-12-10', '2026-12-12', NULL, NULL, NULL, NULL, 'Batal');

-- ---------- 9. detail_layanan (11) ----------
INSERT INTO detail_layanan (id_detail, id_booking, id_layanan, jumlah) VALUES
(1,  1,  1, 1),
(2,  1,  2, 1),
(3,  2,  3, 1),
(4,  3,  4, 1),
(5,  4,  1, 1),
(6,  4,  5, 5),
(7,  6,  1, 1),
(8,  6,  5, 4),
(9,  7,  3, 1),
(10, 9,  1, 1),
(11, 11, 3, 1);

-- ---------- 10. vaksinasi (7) ----------
-- Oreo, Coco, dan Simba sengaja belum punya riwayat vaksinasi.
INSERT INTO vaksinasi (id_vaksinasi, id_hewan, id_dokter, jenis_vaksin, tgl_vaksin) VALUES
(1, 1, 1, 'Rabies',      '2026-12-02'),
(2, 1, 2, 'F3 (Tricat)', '2026-06-15'),
(3, 3, 1, 'Rabies',      '2026-05-20'),
(4, 6, 2, 'DHPP',        '2026-08-10'),
(5, 4, 1, 'Rabies',      '2026-03-12'),
(6, 2, 2, 'F3 (Tricat)', '2026-09-01'),
(7, 5, 1, 'DHPP',        '2026-07-07');

-- ---------- 11. pemeriksaan (5) ----------
INSERT INTO pemeriksaan (id_pemeriksaan, id_booking, id_dokter, tgl_periksa, catatan) VALUES
(1, 1, 1, '2026-12-01', 'Sehat saat masuk, berat badan normal'),
(2, 2, 2, '2026-12-02', 'Sehat, disarankan banyak minum'),
(3, 4, 1, '2026-11-22', 'Sehat, nafsu makan baik'),
(4, 6, 2, '2026-12-06', 'Sehat, sedikit stres di hari pertama'),
(5, 7, 1, '2026-12-07', 'Kulit sedikit kemerahan, diberi salep');

-- ---------- 12. perawatan_harian (11) ----------
-- Info makan dicatat di kolom catatan.
INSERT INTO perawatan_harian (id_perawatan, id_booking, id_petugas, tgl_perawatan, kondisi, catatan) VALUES
(1,  1, 1, '2026-12-01', 'Sehat', 'Makan 2x, habis'),
(2,  1, 2, '2026-12-02', 'Sehat', 'Makan 2x, minum banyak'),
(3,  1, 1, '2026-12-03', 'Sehat', 'Makan 2x, bermain aktif'),
(4,  2, 2, '2026-12-02', 'Sehat', 'Makan 2x, jalan pagi'),
(5,  2, 1, '2026-12-03', 'Sehat', 'Makan 2x, jalan sore'),
(6,  6, 1, '2026-12-06', 'Cemas', 'Makan 1x, belum nyaman'),
(7,  6, 2, '2026-12-07', 'Sehat', 'Makan 2x, mulai tenang'),
(8,  6, 1, '2026-12-08', 'Sehat', 'Makan 2x, habis'),
(9,  7, 2, '2026-12-07', 'Sehat', 'Makan 2x, aktif'),
(10, 7, 2, '2026-12-08', 'Sehat', 'Makan 2x, bermain'),
(11, 8, 3, '2026-12-07', 'Sehat', 'Makan 2x, jalan pagi');

-- ---------- 13. pembayaran (4) ----------
-- Hanya booking 1-4 yang sudah lunas.
-- Booking 5 (Selesai) belum dibayar; booking 6-12 belum ada record pembayaran.
INSERT INTO pembayaran (id_booking, tgl_bayar, metode_bayar, jumlah_bayar, status_bayar) VALUES
(1, '2026-12-04', 'Transfer', 345000, 'Lunas'),
(2, '2026-12-05', 'Tunai',    350000, 'Lunas'),
(3, '2026-11-18', 'E-Wallet', 175000, 'Lunas'),
(4, '2026-11-27', 'Transfer', 550000, 'Lunas');
