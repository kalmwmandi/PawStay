-- =====================================================
-- PawStay - transaction/pembayaran.sql
-- Pemilik : Anggota 3
-- Kebutuhan nomor 19: pembayaran booking dalam satu transaction
--
-- Aturan: - booking harus ada dan berstatus 'Selesai' (sudah check-out)
--         - metode bayar: Tunai, Transfer, atau E-Wallet
--         - booking yang sudah Lunas tidak boleh dibayar lagi
--         - jumlah bayar diambil dari function hitungTotalBiaya
--           (tidak dihitung ulang di sini)
--         - jika ada error apa pun: ROLLBACK, tidak ada data yang tersimpan
--         - tabel pembayaran memakai id_booking sebagai PK (1 booking = 1 record)
-- Jalankan setelah 01, 02, 03, dan function/hitung_total_biaya.sql.
-- =====================================================

USE pawstay;

DROP PROCEDURE IF EXISTS bayar_booking;

DELIMITER //

CREATE PROCEDURE bayar_booking(
    IN id_booking_input INT,
    IN metode_bayar_input VARCHAR(20),
    OUT total_bayar DECIMAL(12,2)
)
BEGIN
    DECLARE status_booking_terpilih VARCHAR(20) DEFAULT NULL;
    DECLARE status_bayar_terpilih VARCHAR(20) DEFAULT NULL;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    SET total_bayar = NULL;

    START TRANSACTION;

    SELECT booking.status_booking INTO status_booking_terpilih
    FROM booking
    WHERE booking.id_booking = id_booking_input
    FOR UPDATE;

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
    WHERE pembayaran.id_booking = id_booking_input
    FOR UPDATE;

    IF status_bayar_terpilih = 'Lunas' THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Booking ini sudah lunas';
    END IF;

    SET total_bayar = hitungTotalBiaya(id_booking_input);

    IF total_bayar IS NULL THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Total biaya tidak dapat dihitung';
    END IF;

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

    COMMIT;
END //

DELIMITER ;

-- ---------- Contoh pengujian (jalankan manual, satu per satu) ----------
-- Kondisi awal: 4 record pembayaran (booking 1-4)
--   SELECT COUNT(*) AS jumlah_pembayaran_sebelum FROM pembayaran;
--
-- Uji gagal (semuanya harus error 1644 dan di-ROLLBACK):
--   CALL bayar_booking(999, 'Transfer', @total_bayar);   -- booking tidak ditemukan
--   CALL bayar_booking(7, 'Transfer', @total_bayar);     -- booking masih Check-in
--   CALL bayar_booking(5, 'Kripto', @total_bayar);       -- metode tidak valid
--   CALL bayar_booking(1, 'Tunai', @total_bayar);        -- sudah lunas
--   SELECT COUNT(*) AS jumlah_pembayaran_setelah_gagal FROM pembayaran;   -- tetap 4
--
-- Uji berhasil (booking 5: Selesai, belum punya record pembayaran):
--   CALL bayar_booking(5, 'Transfer', @total_bayar);
--   SELECT @total_bayar AS total_bayar;                  -- 300000.00
--   SELECT * FROM pembayaran WHERE id_booking = 5;
--   SELECT COUNT(*) AS jumlah_pembayaran_setelah_berhasil FROM pembayaran;  -- 5
