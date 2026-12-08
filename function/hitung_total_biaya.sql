-- =====================================================
-- PawStay - function/hitung_total_biaya.sql
-- Pemilik : Anggota 1
-- Kebutuhan nomor 18: menghitung total biaya penitipan
--
-- Rumus : total = (tarif kandang per hari x lama menginap)
--                 + total layanan tambahan
-- Aturan: - lama menginap = tgl_keluar - tgl_masuk (tanggal rencana booking)
--         - minimal dihitung 1 hari (kalau masuk dan keluar di hari yang sama)
--         - kalau id_booking tidak ditemukan, hasilnya NULL
-- Jalankan setelah 01, 02, dan 03 di folder database.
-- =====================================================

USE pawstay;

DROP FUNCTION IF EXISTS hitungTotalBiaya;

DELIMITER //

-- NOT DETERMINISTIC karena hasilnya bergantung pada isi tabel
-- (tarif atau harga layanan bisa berubah). READS SQL DATA karena
-- function ini membaca tabel tanpa mengubahnya.
CREATE FUNCTION hitungTotalBiaya(p_id_booking INT)
RETURNS DECIMAL(12,2)
NOT DETERMINISTIC
READS SQL DATA
BEGIN
    DECLARE v_tarif   DECIMAL(10,2);
    DECLARE v_hari    INT;
    DECLARE v_layanan DECIMAL(12,2);

    -- Ambil tarif kandang dan lama menginap dari booking
    SELECT tipe_kandang.tarif_per_hari, DATEDIFF(booking.tgl_keluar, booking.tgl_masuk)
    INTO v_tarif, v_hari
    FROM booking
    JOIN kandang ON booking.id_kandang = kandang.id_kandang
    JOIN tipe_kandang ON kandang.id_tipe = tipe_kandang.id_tipe
    WHERE booking.id_booking = p_id_booking;

    -- Booking tidak ditemukan
    IF v_tarif IS NULL THEN
        RETURN NULL;
    END IF;

    -- Minimal 1 hari
    IF v_hari < 1 THEN
        SET v_hari = 1;
    END IF;

    -- Total layanan tambahan (0 kalau tidak ada layanan)
    SELECT COALESCE(SUM(layanan.harga * detail_layanan.jumlah), 0)
    INTO v_layanan
    FROM detail_layanan
    JOIN layanan ON detail_layanan.id_layanan = layanan.id_layanan
    WHERE detail_layanan.id_booking = p_id_booking;

    RETURN v_tarif * v_hari + v_layanan;
END //

DELIMITER ;

-- ---------- Contoh pemakaian ----------
-- 1) Satu booking:
--    SELECT hitungTotalBiaya(1);              -- hasil: 345000.00
-- 2) Semua booking:
--    SELECT id_booking, status_booking, hitungTotalBiaya(id_booking) AS total_biaya
--    FROM booking;
-- 3) Booking yang tidak ada:
--    SELECT hitungTotalBiaya(999);            -- hasil: NULL
