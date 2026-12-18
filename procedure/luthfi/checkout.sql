USE pawstay;

DROP PROCEDURE IF EXISTS checkout_booking;

DELIMITER //

-- Fitur 11: Mencatat check-out beserta petugas penyerah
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
