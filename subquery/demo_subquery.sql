-- =====================================================
-- PawStay - subquery/demo_subquery.sql
-- Pemilik : Anggota 1
-- Demonstrasi subquery (kebutuhan nomor 15 dan pendukung)
-- Jalankan setelah 01, 02, dan 03 di folder database.
-- =====================================================

USE pawstay;

-- 1) Subquery di WHERE (IN)
--    Tampilkan hewan yang memiliki riwayat vaksinasi.
SELECT id_hewan, nama_hewan, jenis_hewan
FROM hewan
WHERE id_hewan IN (SELECT id_hewan FROM vaksinasi);

-- 2) Subquery di SELECT (satu nilai per baris)
--    Tampilkan setiap hewan beserta jumlah vaksinasinya.
--    Hewan yang belum pernah divaksin tampil dengan nilai 0.
SELECT hewan.nama_hewan,
       (SELECT COUNT(*) FROM vaksinasi WHERE vaksinasi.id_hewan = hewan.id_hewan) AS jumlah_vaksin
FROM hewan;

-- 3) Subquery di WHERE (perbandingan dengan nilai agregat)
--    Tampilkan layanan yang harganya di atas rata-rata harga semua layanan.
SELECT nama_layanan, harga
FROM layanan
WHERE harga > (SELECT AVG(harga) FROM layanan);
