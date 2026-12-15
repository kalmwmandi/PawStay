-- =====================================================
-- PawStay - procedure/anggota_3/perawatan_harian.sql
-- Pemilik : Anggota 3
-- Kebutuhan nomor 17: pencatatan perawatan harian hewan
--
-- Aturan: - booking harus ada dan berstatus 'Check-in'
--         - petugas harus ada di tabel petugas
--         - tanggal perawatan tidak boleh sebelum tanggal check-in
--         - info makan dicatat di kolom catatan, jadi catatan wajib diisi
-- Jalankan setelah 01, 02, dan 03 di folder database.
-- =====================================================

USE pawstay;

DROP PROCEDURE IF EXISTS catat_perawatan_harian;

DELIMITER //

CREATE PROCEDURE catat_perawatan_harian(
    IN id_booking_input INT,
    IN id_petugas_input INT,
    IN tgl_perawatan_input DATE,
    IN kondisi_input VARCHAR(50),
    IN catatan_input TEXT
)
BEGIN
    DECLARE status_booking_terpilih VARCHAR(20) DEFAULT NULL;
    DECLARE tgl_checkin_terpilih DATE DEFAULT NULL;
    DECLARE jumlah_petugas INT DEFAULT 0;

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
        SET MESSAGE_TEXT = 'Perawatan harian hanya bisa untuk hewan yang sedang Check-in';
    END IF;

    SELECT COUNT(*) INTO jumlah_petugas
    FROM petugas
    WHERE petugas.id_petugas = id_petugas_input;

    IF jumlah_petugas = 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Petugas tidak ditemukan';
    END IF;

    IF tgl_perawatan_input < tgl_checkin_terpilih THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Tanggal perawatan tidak boleh sebelum tanggal check-in';
    END IF;

    IF catatan_input IS NULL OR TRIM(catatan_input) = '' THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Catatan (info makan) wajib diisi';
    END IF;

    INSERT INTO perawatan_harian (id_booking, id_petugas, tgl_perawatan, kondisi, catatan)
    VALUES (id_booking_input, id_petugas_input, tgl_perawatan_input, kondisi_input, catatan_input);

    SELECT perawatan_harian.id_perawatan,
           perawatan_harian.id_booking,
           petugas.nama_petugas,
           perawatan_harian.tgl_perawatan,
           perawatan_harian.kondisi,
           perawatan_harian.catatan
    FROM perawatan_harian
    JOIN petugas ON perawatan_harian.id_petugas = petugas.id_petugas
    WHERE perawatan_harian.id_perawatan = LAST_INSERT_ID();
END //

DELIMITER ;

-- ---------- Contoh pengujian (jalankan manual, satu per satu) ----------
-- Uji gagal (semuanya harus error 1644):
--   CALL catat_perawatan_harian(999, 1, '2026-12-09', 'Sehat', 'Makan 2x');   -- booking tidak ditemukan
--   CALL catat_perawatan_harian(9, 1, '2026-12-09', 'Sehat', 'Makan 2x');     -- booking Dipesan
--   CALL catat_perawatan_harian(7, 99, '2026-12-09', 'Sehat', 'Makan 2x');    -- petugas tidak ada
--   CALL catat_perawatan_harian(7, 2, '2026-12-09', 'Sehat', '');             -- catatan kosong
-- Uji berhasil (booking 7 berstatus Check-in):
--   CALL catat_perawatan_harian(7, 2, '2026-12-09', 'Sehat', 'Makan 2x, bermain aktif');
--   SELECT * FROM perawatan_harian WHERE id_booking = 7 ORDER BY tgl_perawatan;
