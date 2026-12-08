-- =====================================================
-- PawStay - view/laporan_view.sql
-- Pemilik : Anggota 1
-- Kebutuhan nomor 20: tiga laporan dalam bentuk View
--   1) v_laporan_pemesanan       : daftar pemesanan lengkap
--   2) v_laporan_pendapatan      : pendapatan per bulan
--   3) v_laporan_hunian_kandang  : tingkat hunian kandang per tipe
-- Jalankan SETELAH database, tabel, data dummy, dan
-- function/hitung_total_biaya.sql (View 1 memakai function itu).
-- =====================================================

USE pawstay;

-- ---------- 1. Laporan pemesanan ----------
-- Total biaya diambil dari function hitungTotalBiaya (tidak dihitung ulang).
-- Booking yang belum punya record pembayaran ditampilkan "Belum Dibayar".
CREATE OR REPLACE VIEW v_laporan_pemesanan AS
SELECT b.id_booking,
       p.nama_pemilik,
       h.nama_hewan,
       h.jenis_hewan,
       k.nomor_kandang,
       t.nama_tipe,
       b.tgl_masuk,
       b.tgl_keluar,
       b.status_booking,
       hitungTotalBiaya(b.id_booking) AS total_biaya,
       COALESCE(pb.status_bayar, 'Belum Dibayar') AS status_bayar
FROM booking b
JOIN hewan h        ON b.id_hewan = h.id_hewan
JOIN pemilik p      ON h.id_pemilik = p.id_pemilik
JOIN kandang k      ON b.id_kandang = k.id_kandang
JOIN tipe_kandang t ON k.id_tipe = t.id_tipe
LEFT JOIN pembayaran pb ON b.id_booking = pb.id_booking
ORDER BY b.id_booking;

-- ---------- 2. Laporan pendapatan per bulan ----------
-- Hanya pembayaran berstatus Lunas yang dihitung sebagai pendapatan.
CREATE OR REPLACE VIEW v_laporan_pendapatan AS
SELECT YEAR(tgl_bayar)  AS tahun,
       MONTH(tgl_bayar) AS bulan,
       COUNT(*)         AS jumlah_transaksi,
       SUM(jumlah_bayar) AS total_pendapatan
FROM pembayaran
WHERE status_bayar = 'Lunas'
GROUP BY YEAR(tgl_bayar), MONTH(tgl_bayar)
ORDER BY tahun, bulan;

-- ---------- 3. Laporan tingkat hunian kandang ----------
-- Dihitung dari status kandang saat ini.
-- persen_hunian = kandang Terisi / seluruh kandang pada tipe itu x 100.
CREATE OR REPLACE VIEW v_laporan_hunian_kandang AS
SELECT t.nama_tipe,
       COUNT(*) AS total_kandang,
       SUM(CASE WHEN k.status = 'Terisi'    THEN 1 ELSE 0 END) AS kandang_terisi,
       SUM(CASE WHEN k.status = 'Tersedia'  THEN 1 ELSE 0 END) AS kandang_tersedia,
       SUM(CASE WHEN k.status = 'Perawatan' THEN 1 ELSE 0 END) AS kandang_perawatan,
       ROUND(SUM(CASE WHEN k.status = 'Terisi' THEN 1 ELSE 0 END) * 100 / COUNT(*), 2) AS persen_hunian
FROM kandang k
JOIN tipe_kandang t ON k.id_tipe = t.id_tipe
GROUP BY t.id_tipe, t.nama_tipe;

-- ---------- Contoh pemakaian ----------
SELECT * FROM v_laporan_pemesanan;
SELECT * FROM v_laporan_pendapatan;
SELECT * FROM v_laporan_hunian_kandang;

-- Contoh pengembangan (jalankan sendiri bila perlu):
--   Pendapatan satu bulan tertentu:
--     SELECT * FROM v_laporan_pendapatan WHERE tahun = 2026 AND bulan = 12;
--   Hunian seluruh kandang:
--     SELECT ROUND(SUM(kandang_terisi) * 100 / SUM(total_kandang), 2) AS persen_hunian_total
--     FROM v_laporan_hunian_kandang;
