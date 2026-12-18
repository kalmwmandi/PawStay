USE pawstay;

DROP FUNCTION IF EXISTS hitungTotalBiaya;

DELIMITER //

-- Fitur 18: Menghitung total biaya (tarif x lama menginap + layanan)
CREATE FUNCTION hitungTotalBiaya(p_id_booking INT)
RETURNS DECIMAL(12,2)
NOT DETERMINISTIC
READS SQL DATA
BEGIN
    DECLARE v_tarif   DECIMAL(10,2);
    DECLARE v_hari    INT;
    DECLARE v_layanan DECIMAL(12,2);

    SELECT tipe_kandang.tarif_per_hari, DATEDIFF(booking.tgl_keluar, booking.tgl_masuk)
    INTO v_tarif, v_hari
    FROM booking
    JOIN kandang ON booking.id_kandang = kandang.id_kandang
    JOIN tipe_kandang ON kandang.id_tipe = tipe_kandang.id_tipe
    WHERE booking.id_booking = p_id_booking;

    IF v_tarif IS NULL THEN
        RETURN NULL;
    END IF;

    IF v_hari < 1 THEN
        SET v_hari = 1;
    END IF;

    SELECT COALESCE(SUM(layanan.harga * detail_layanan.jumlah), 0)
    INTO v_layanan
    FROM detail_layanan
    JOIN layanan ON detail_layanan.id_layanan = layanan.id_layanan
    WHERE detail_layanan.id_booking = p_id_booking;

    RETURN v_tarif * v_hari + v_layanan;
END //

DELIMITER ;
