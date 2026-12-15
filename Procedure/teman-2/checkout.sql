-- =====================================================
-- PawStay - procedure/anggota_3/checkout.sql
-- Pemilik : Anggota 3
-- Kebutuhan nomor 11: proses check-out hewan
--
-- Aturan: - booking harus ada dan berstatus 'Check-in'
--         - petugas check-out harus ada di tabel petugas
--         - yang diubah: id_petugas_checkout, waktu_checkout (NOW()),
--           status_booking menjadi 'Selesai'
--         - status kandang TIDAK diubah di sini; itu tugas trigger
--           status kandang (kebutuhan nomor 12, Anggota 2)
-- Jalankan setelah 01, 02, 03, dan function/hitung_total_biaya.sql
-- (procedure ini memanggil function hitungTotalBiaya).
-- =====================================================

USE pawstay;

DROP PROCEDURE IF EXISTS checkout_booking;

DELIMITER //

CREATE PROCEDURE checkout_booking(
    IN id_booking_input INT,
    IN id_petugas_input INT
)
BEGIN
    DECLARE status_booking_terpilih VARCHAR(20) DEFAULT NULL;
    DECLARE jumlah_petugas INT DEFAULT 0;

    SELECT booking.status_booking INTO status_booking_terpilih
    FROM booking
    WHERE booking.id_booking = id_booking_input;

    IF status_booking_terpilih IS NULL THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Booking tidak ditemukan';
    END IF;

    IF status_booking_terpilih <> 'Check-in' THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Check-out hanya bisa untuk booking berstatus Check-in';
    END IF;

    SELECT COUNT(*) INTO jumlah_petugas
    FROM petugas
    WHERE petugas.id_petugas = id_petugas_input;

    IF jumlah_petugas = 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Petugas tidak ditemukan';
    END IF;

    UPDATE booking
    SET id_petugas_checkout = id_petugas_input,
        waktu_checkout = NOW(),
        status_booking = 'Selesai'
    WHERE booking.id_booking = id_booking_input;

    SELECT booking.id_booking,
           booking.status_booking,
           booking.waktu_checkout,
           hitungTotalBiaya(booking.id_booking) AS total_biaya
    FROM booking
    WHERE booking.id_booking = id_booking_input;
END //

DELIMITER ;

-- ---------- Contoh pengujian (jalankan manual, satu per satu) ----------
-- Uji gagal (semuanya harus error 1644):
--   CALL checkout_booking(999, 1);   -- booking tidak ditemukan
--   CALL checkout_booking(9, 1);     -- booking Dipesan, belum check-in
--   CALL checkout_booking(5, 1);     -- booking sudah Selesai
--   CALL checkout_booking(6, 99);    -- petugas tidak ada
-- Uji berhasil (booking 6 berstatus Check-in, total_biaya = 355000.00):
--   CALL checkout_booking(6, 1);
--   SELECT * FROM booking WHERE id_booking = 6;
-- Booking 6 hanya bisa di-check-out sekali. Untuk mengulang, kembalikan
-- data dummy (jalankan lagi 02_create_tables.sql dan 03_insert_dummy.sql).
