USE pawstay;

DROP TRIGGER IF EXISTS trg_kandang_after_booking_insert;
DROP TRIGGER IF EXISTS trg_kandang_after_booking_update;

DELIMITER //

-- Fitur 12: Status kandang berubah otomatis saat check-in dan check-out
CREATE TRIGGER trg_kandang_after_booking_insert
AFTER INSERT ON booking
FOR EACH ROW
BEGIN
    IF NEW.status_booking = 'Check-in' THEN
        UPDATE kandang SET status = 'Terisi'
        WHERE id_kandang = NEW.id_kandang AND status <> 'Perawatan';
    END IF;
END //

-- Fitur 12: Status kandang berubah otomatis saat check-in dan check-out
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
