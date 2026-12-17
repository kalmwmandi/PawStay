-- =====================================================
-- PawStay - procedure/fadhil/checkin.sql
-- Pemilik : Fadhil
-- Kebutuhan nomor 10: Stored Procedure check-in hewan
--
-- Aturan:
--   - Booking harus ada dan berstatus 'Dipesan'
--   - Petugas check-in harus terdaftar di tabel petugas
--   - Kandang harus berstatus 'Tersedia'
--   - Yang diubah: id_petugas_checkin, waktu_checkin (NOW()),
--     status_booking menjadi 'Check-in'
-- Jalankan setelah 01, 02, 03, dan trigger/status_kandang.sql.
-- =====================================================

USE pawstay;

DROP PROCEDURE IF EXISTS checkin_booking;

DELIMITER //

CREATE PROCEDURE checkin_booking(
    IN id_booking_input INT,
    IN id_petugas_input INT
)
BEGIN
    DECLARE status_booking_terpilih VARCHAR(20) DEFAULT NULL;
    DECLARE jumlah_petugas INT DEFAULT 0;
    DECLARE status_kandang_terpilih VARCHAR(20) DEFAULT NULL;

    SELECT status_booking INTO status_booking_terpilih
    FROM booking
    WHERE id_booking = id_booking_input;

    IF status_booking_terpilih IS NULL THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Booking tidak ditemukan';
    END IF;

    IF status_booking_terpilih <> 'Dipesan' THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Check-in hanya bisa untuk booking berstatus Dipesan';
    END IF;

    SELECT COUNT(*) INTO jumlah_petugas
    FROM petugas
    WHERE id_petugas = id_petugas_input;

    IF jumlah_petugas = 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Petugas tidak ditemukan';
    END IF;

    SELECT kandang.status INTO status_kandang_terpilih
    FROM booking
    JOIN kandang ON booking.id_kandang = kandang.id_kandang
    WHERE booking.id_booking = id_booking_input;

    IF status_kandang_terpilih <> 'Tersedia' THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Kandang masih terisi atau sedang perawatan';
    END IF;

    UPDATE booking
    SET id_petugas_checkin = id_petugas_input,
        waktu_checkin = NOW(),
        status_booking = 'Check-in'
    WHERE id_booking = id_booking_input;

    SELECT booking.id_booking,
           hewan.nama_hewan,
           kandang.nomor_kandang,
           petugas.nama_petugas AS petugas_checkin,
           booking.waktu_checkin,
           booking.status_booking
    FROM booking
    JOIN hewan ON booking.id_hewan = hewan.id_hewan
    JOIN kandang ON booking.id_kandang = kandang.id_kandang
    JOIN petugas ON booking.id_petugas_checkin = petugas.id_petugas
    WHERE booking.id_booking = id_booking_input;
END //

DELIMITER ;

-- ---------- Contoh pengujian (jalankan manual, satu per satu) ----------
-- Uji gagal (semuanya harus error 1644):
--   CALL checkin_booking(999, 1);  -- booking tidak ditemukan
--   CALL checkin_booking(6, 1);    -- booking sudah Check-in
--   CALL checkin_booking(5, 1);    -- booking sudah Selesai
--   CALL checkin_booking(9, 99);   -- petugas tidak ada
-- Uji berhasil (booking 9 di data dummy berstatus 'Dipesan'):
--   CALL checkin_booking(9, 1);
--   SELECT * FROM booking WHERE id_booking = 9;