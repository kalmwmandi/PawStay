USE pawstay;

DROP PROCEDURE IF EXISTS bayar_booking;

DELIMITER //

-- Fitur 19: Mencatat pembayaran (transaction)
CREATE PROCEDURE bayar_booking(
    IN id_booking_input INT,
    IN metode_bayar_input VARCHAR(20),
    OUT total_bayar DECIMAL(12,2)
)
BEGIN
    DECLARE status_booking_terpilih VARCHAR(20) DEFAULT NULL;
    DECLARE status_bayar_terpilih VARCHAR(20) DEFAULT NULL;

    SET total_bayar = NULL;

    SELECT booking.status_booking INTO status_booking_terpilih
    FROM booking
    WHERE booking.id_booking = id_booking_input;

    IF status_booking_terpilih IS NULL THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Booking tidak ditemukan';
    END IF;

    IF status_booking_terpilih <> 'Selesai' THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Pembayaran hanya bisa untuk booking berstatus Selesai (sudah check-out)';
    END IF;

    IF metode_bayar_input NOT IN ('Tunai', 'Transfer', 'E-Wallet') THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Metode bayar harus Tunai, Transfer, atau E-Wallet';
    END IF;

    SELECT pembayaran.status_bayar INTO status_bayar_terpilih
    FROM pembayaran
    WHERE pembayaran.id_booking = id_booking_input;

    IF status_bayar_terpilih = 'Lunas' THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Booking ini sudah lunas';
    END IF;

    SET total_bayar = hitungTotalBiaya(id_booking_input);

    IF total_bayar IS NULL THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Total biaya tidak dapat dihitung';
    END IF;

    START TRANSACTION;

    IF status_bayar_terpilih IS NULL THEN
        INSERT INTO pembayaran (id_booking, tgl_bayar, metode_bayar, jumlah_bayar, status_bayar)
        VALUES (id_booking_input, CURDATE(), metode_bayar_input, total_bayar, 'Lunas');
    ELSE
        UPDATE pembayaran
        SET tgl_bayar = CURDATE(),
            metode_bayar = metode_bayar_input,
            jumlah_bayar = total_bayar,
            status_bayar = 'Lunas'
        WHERE pembayaran.id_booking = id_booking_input;
    END IF;

    IF total_bayar > 0 THEN
        COMMIT;
    ELSE
        ROLLBACK;
    END IF;
END //

DELIMITER ;
