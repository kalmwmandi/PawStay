-- =====================================================
-- PawStay - procedure/fadhil/checkin.sql
-- Pemilik : Fadhil
-- Kebutuhan nomor 10: Stored Procedure check-in hewan
--
-- Aturan:
--   - Booking harus ada dan berstatus 'Dipesan'
--   - Petugas check-in harus terdaftar di tabel petugas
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

    UPDATE booking
    SET id_petugas_checkin = id_petugas_input,
        waktu_checkin = NOW(),
        status_booking = 'Check-in'
    WHERE id_booking = id_booking_input;

    SELECT b.id_booking,
           h.nama_hewan,
           k.nomor_kandang,
           p.nama_petugas AS petugas_checkin,
           b.waktu_checkin,
           b.status_booking
    FROM booking b
    JOIN hewan h ON b.id_hewan = h.id_hewan
    JOIN kandang k ON b.id_kandang = k.id_kandang
    JOIN petugas p ON b.id_petugas_checkin = p.id_petugas
    WHERE b.id_booking = id_booking_input;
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