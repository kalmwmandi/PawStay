USE pawstay;

DROP PROCEDURE IF EXISTS tambah_booking;

DELIMITER //

-- Fitur 08: Mencatat pemesanan penitipan
CREATE PROCEDURE tambah_booking(
    IN id_hewan_input INT,
    IN id_kandang_input INT,
    IN tgl_masuk_input DATE,
    IN tgl_keluar_input DATE
)
BEGIN
    DECLARE jumlah_hewan INT DEFAULT 0;
    DECLARE status_kandang_terpilih VARCHAR(20) DEFAULT NULL;
    DECLARE id_booking_baru INT;
    DECLARE jumlah_bentrok INT DEFAULT 0;

    SELECT COUNT(*) INTO jumlah_hewan
    FROM hewan
    WHERE id_hewan = id_hewan_input;

    IF jumlah_hewan = 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Hewan tidak ditemukan';
    END IF;

    SELECT status INTO status_kandang_terpilih
    FROM kandang
    WHERE id_kandang = id_kandang_input;

    IF status_kandang_terpilih IS NULL THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Kandang tidak ditemukan';
    END IF;

    IF status_kandang_terpilih = 'Perawatan' THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Kandang sedang perawatan';
    END IF;

    IF tgl_keluar_input <= tgl_masuk_input THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Tanggal keluar harus setelah tanggal masuk';
    END IF;

    -- Fitur 09: Mencegah kandang dipesan ganda pada tanggal yang sama
    SELECT COUNT(*) INTO jumlah_bentrok
    FROM booking
    WHERE id_kandang = id_kandang_input
      AND status_booking IN ('Dipesan', 'Check-in')
      AND tgl_masuk < tgl_keluar_input
      AND tgl_keluar > tgl_masuk_input;

    IF jumlah_bentrok > 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Kandang sudah dipesan pada tanggal tersebut';
    END IF;

    INSERT INTO booking (
        id_hewan,
        id_kandang,
        tgl_booking,
        tgl_masuk,
        tgl_keluar,
        status_booking
    ) VALUES (
        id_hewan_input,
        id_kandang_input,
        CURDATE(),
        tgl_masuk_input,
        tgl_keluar_input,
        'Dipesan'
    );

    SET id_booking_baru = LAST_INSERT_ID();

    SELECT booking.id_booking,
           hewan.nama_hewan,
           kandang.nomor_kandang,
           kandang.status AS status_kandang_terbaru,
           booking.tgl_masuk,
           booking.tgl_keluar,
           booking.status_booking
    FROM booking
    JOIN hewan ON booking.id_hewan = hewan.id_hewan
    JOIN kandang ON booking.id_kandang = kandang.id_kandang
    WHERE booking.id_booking = id_booking_baru;
END //

DELIMITER ;
