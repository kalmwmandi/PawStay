-- =====================================================
-- PawStay - procedure/fadhil/demo_looping.sql
-- Pemilik : Fadhil
-- Demonstrasi looping dengan WHILE
-- Jalankan setelah 01, 02, dan 03.
-- =====================================================

USE pawstay;

DROP PROCEDURE IF EXISTS rekap_ketersediaan_kandang;
DROP PROCEDURE IF EXISTS simulasi_jadwal_menginap;

DELIMITER //

-- 1. Rekap status kandang, satu tipe setiap putaran
CREATE PROCEDURE rekap_ketersediaan_kandang()
BEGIN
    DECLARE id_sekarang INT DEFAULT 1;
    DECLARE id_terakhir INT;

    SELECT MAX(id_tipe) INTO id_terakhir FROM tipe_kandang;

    WHILE id_sekarang <= id_terakhir DO
        SELECT tipe_kandang.nama_tipe,
               SUM(CASE WHEN kandang.status = 'Tersedia' THEN 1 ELSE 0 END) AS jumlah_tersedia,
               SUM(CASE WHEN kandang.status = 'Terisi' THEN 1 ELSE 0 END) AS jumlah_terisi,
               SUM(CASE WHEN kandang.status = 'Perawatan' THEN 1 ELSE 0 END) AS jumlah_perawatan
        FROM tipe_kandang
        JOIN kandang ON tipe_kandang.id_tipe = kandang.id_tipe
        WHERE tipe_kandang.id_tipe = id_sekarang
        GROUP BY tipe_kandang.nama_tipe;

        SET id_sekarang = id_sekarang + 1;
    END WHILE;
END //

-- 2. Jadwal menginap, satu hari setiap putaran
CREATE PROCEDURE simulasi_jadwal_menginap(
    IN id_booking_input INT
)
BEGIN
    DECLARE tanggal_jalan DATE;
    DECLARE tanggal_keluar DATE;
    DECLARE hari INT DEFAULT 1;

    SELECT tgl_masuk, tgl_keluar INTO tanggal_jalan, tanggal_keluar
    FROM booking
    WHERE id_booking = id_booking_input;

    IF tanggal_jalan IS NULL THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Booking tidak ditemukan';
    END IF;

    WHILE tanggal_jalan < tanggal_keluar DO
        SELECT hari AS hari_ke, tanggal_jalan AS tanggal;

        SET tanggal_jalan = DATE_ADD(tanggal_jalan, INTERVAL 1 DAY);
        SET hari = hari + 1;
    END WHILE;
END //

DELIMITER ;

-- ---------- Contoh pengujian ----------
-- CALL rekap_ketersediaan_kandang();
-- CALL simulasi_jadwal_menginap(6);
