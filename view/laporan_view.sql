USE pawstay;

-- Fitur 20: Laporan pemesanan
CREATE OR REPLACE VIEW v_laporan_pemesanan AS
SELECT booking.id_booking,
       pemilik.nama_pemilik,
       hewan.nama_hewan,
       hewan.jenis_hewan,
       kandang.nomor_kandang,
       tipe_kandang.nama_tipe,
       booking.tgl_masuk,
       booking.tgl_keluar,
       booking.status_booking,
       hitungTotalBiaya(booking.id_booking) AS total_biaya,
       COALESCE(pembayaran.status_bayar, 'Belum Dibayar') AS status_bayar
FROM booking
JOIN hewan           ON booking.id_hewan = hewan.id_hewan
JOIN pemilik         ON hewan.id_pemilik = pemilik.id_pemilik
JOIN kandang         ON booking.id_kandang = kandang.id_kandang
JOIN tipe_kandang    ON kandang.id_tipe = tipe_kandang.id_tipe
LEFT JOIN pembayaran ON booking.id_booking = pembayaran.id_booking
ORDER BY booking.id_booking;

-- Fitur 20: Laporan pendapatan per periode
CREATE OR REPLACE VIEW v_laporan_pendapatan AS
SELECT YEAR(tgl_bayar)  AS tahun,
       MONTH(tgl_bayar) AS bulan,
       COUNT(*)         AS jumlah_transaksi,
       SUM(jumlah_bayar) AS total_pendapatan
FROM pembayaran
WHERE status_bayar = 'Lunas'
GROUP BY YEAR(tgl_bayar), MONTH(tgl_bayar)
ORDER BY tahun, bulan;

-- Fitur 20: Laporan tingkat hunian kandang
CREATE OR REPLACE VIEW v_laporan_hunian_kandang AS
SELECT tipe_kandang.nama_tipe,
       COUNT(*) AS total_kandang,
       SUM(CASE WHEN kandang.status = 'Terisi'    THEN 1 ELSE 0 END) AS kandang_terisi,
       SUM(CASE WHEN kandang.status = 'Tersedia'  THEN 1 ELSE 0 END) AS kandang_tersedia,
       SUM(CASE WHEN kandang.status = 'Perawatan' THEN 1 ELSE 0 END) AS kandang_perawatan,
       ROUND(SUM(CASE WHEN kandang.status = 'Terisi' THEN 1 ELSE 0 END) * 100 / COUNT(*), 2) AS persen_hunian
FROM kandang
JOIN tipe_kandang ON kandang.id_tipe = tipe_kandang.id_tipe
GROUP BY tipe_kandang.id_tipe, tipe_kandang.nama_tipe;

SELECT * FROM v_laporan_pemesanan;
SELECT * FROM v_laporan_pendapatan;
SELECT * FROM v_laporan_hunian_kandang;
