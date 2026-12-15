-- =====================================================
-- PawStay - procedure/anggota_3/pemeriksaan.sql
-- Pemilik : Anggota 3
-- Kebutuhan nomor 16: pencatatan pemeriksaan kesehatan hewan
--
-- Aturan: - booking harus ada dan berstatus 'Check-in'
--         - dokter harus ada di tabel dokter
--         - tanggal periksa tidak boleh sebelum tanggal check-in
-- Jalankan setelah 01, 02, dan 03 di folder database.
-- =====================================================

USE pawstay;

DROP PROCEDURE IF EXISTS tambah_pemeriksaan;

DELIMITER //

CREATE PROCEDURE tambah_pemeriksaan(
    IN id_booking_input INT,
    IN id_dokter_input INT,
    IN tgl_periksa_input DATE,
    IN catatan_input TEXT
)
BEGIN
    DECLARE status_booking_terpilih VARCHAR(20) DEFAULT NULL;
    DECLARE tgl_checkin_terpilih DATE DEFAULT NULL;
    DECLARE jumlah_dokter INT DEFAULT 0;

    SELECT booking.status_booking, DATE(booking.waktu_checkin)
    INTO status_booking_terpilih, tgl_checkin_terpilih
    FROM booking
    WHERE booking.id_booking = id_booking_input;

    IF status_booking_terpilih IS NULL THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Booking tidak ditemukan';
    END IF;

    IF status_booking_terpilih <> 'Check-in' THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Pemeriksaan hanya bisa untuk hewan yang sedang Check-in';
    END IF;

    SELECT COUNT(*) INTO jumlah_dokter
    FROM dokter
    WHERE dokter.id_dokter = id_dokter_input;

    IF jumlah_dokter = 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Dokter tidak ditemukan';
    END IF;

    IF tgl_periksa_input < tgl_checkin_terpilih THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Tanggal periksa tidak boleh sebelum tanggal check-in';
    END IF;

    INSERT INTO pemeriksaan (id_booking, id_dokter, tgl_periksa, catatan)
    VALUES (id_booking_input, id_dokter_input, tgl_periksa_input, catatan_input);

    SELECT pemeriksaan.id_pemeriksaan,
           pemeriksaan.id_booking,
           dokter.nama_dokter,
           pemeriksaan.tgl_periksa,
           pemeriksaan.catatan
    FROM pemeriksaan
    JOIN dokter ON pemeriksaan.id_dokter = dokter.id_dokter
    WHERE pemeriksaan.id_pemeriksaan = LAST_INSERT_ID();
END //

DELIMITER ;

-- ---------- Contoh pengujian (jalankan manual, satu per satu) ----------
-- Uji gagal (semuanya harus error 1644):
--   CALL tambah_pemeriksaan(999, 1, '2026-12-08', 'Uji');   -- booking tidak ditemukan
--   CALL tambah_pemeriksaan(9, 1, '2026-12-08', 'Uji');     -- booking Dipesan
--   CALL tambah_pemeriksaan(8, 99, '2026-12-08', 'Uji');    -- dokter tidak ada
--   CALL tambah_pemeriksaan(8, 1, '2026-12-01', 'Uji');     -- sebelum check-in
-- Uji berhasil (booking 8 berstatus Check-in):
--   CALL tambah_pemeriksaan(8, 1, '2026-12-08', 'Sehat, nafsu makan baik');
--   SELECT * FROM pemeriksaan WHERE id_booking = 8;
