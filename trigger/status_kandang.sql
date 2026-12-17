-- =====================================================
-- PawStay - trigger/status_kandang.sql
-- Pemilik : Fadhil
-- Kebutuhan nomor 12: Trigger status kandang otomatis
--
-- Aturan:
--   - Membuat booking 'Dipesan' tidak mengubah status kandang
--   - Saat booking menjadi 'Check-in', kandang menjadi 'Terisi'
--   - Saat booking keluar dari 'Check-in', kandang kembali 'Tersedia'
--   - Kandang 'Perawatan' tidak diubah otomatis
-- Jalankan setelah 01_create_database.sql dan 02_create_tables.sql.
-- =====================================================

USE pawstay;

DROP TRIGGER IF EXISTS trg_kandang_after_booking_insert;
DROP TRIGGER IF EXISTS trg_kandang_after_booking_update;

DELIMITER //

CREATE TRIGGER trg_kandang_after_booking_insert
AFTER INSERT ON booking
FOR EACH ROW
BEGIN
    IF NEW.status_booking = 'Check-in' THEN
        UPDATE kandang SET status = 'Terisi'
        WHERE id_kandang = NEW.id_kandang AND status <> 'Perawatan';
    END IF;
END //

CREATE TRIGGER trg_kandang_after_booking_update
AFTER UPDATE ON booking
FOR EACH ROW
BEGIN
    IF NEW.status_booking = 'Check-in' AND OLD.status_booking <> 'Check-in' THEN
        UPDATE kandang SET status = 'Terisi'
        WHERE id_kandang = NEW.id_kandang AND status <> 'Perawatan';
    ELSEIF OLD.status_booking = 'Check-in' AND NEW.status_booking <> 'Check-in' THEN
        UPDATE kandang SET status = 'Tersedia'
        WHERE id_kandang = NEW.id_kandang AND status = 'Terisi';
    END IF;
END //

DELIMITER ;

-- ---------- Contoh pengujian (jalankan manual, satu per satu) ----------
-- Cek status kandang sebelum dan sesudah check-out (memakai procedure Luthfi):
--   SELECT id_kandang, nomor_kandang, status FROM kandang WHERE id_kandang = 6;
--   CALL checkout_booking(6, 1);
--   SELECT id_kandang, nomor_kandang, status FROM kandang WHERE id_kandang = 6;