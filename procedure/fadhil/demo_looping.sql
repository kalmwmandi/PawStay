-- =====================================================
-- PawStay - procedure/fadhil/demo_looping.sql
-- Pemilik : Fadhil
-- Kebutuhan tambahan: Demonstrasi Looping (LOOP + CURSOR & WHILE)
--
-- Fungsi:
--   1) rekap_ketersediaan_kandang(): Menggunakan CURSOR dan LOOP
--      untuk menelusuri setiap tipe_kandang dan menghitung jumlah
--      kandang tersedia, terisi, perawatan, serta estimasi
--      pendapatan harian.
--   2) simulasi_jadwal_menginap(): Menggunakan WHILE loop untuk
--      menampilkan rincian hari demi hari selama durasi booking tertentu.
-- Jalankan setelah 01, 02, dan 03.
-- =====================================================

USE pawstay;

DROP PROCEDURE IF EXISTS rekap_ketersediaan_kandang;
DROP PROCEDURE IF EXISTS simulasi_jadwal_menginap;

DELIMITER //

-- 1. Demonstrasi LOOP dengan CURSOR
CREATE PROCEDURE rekap_ketersediaan_kandang()
BEGIN
    DECLARE selesai INT DEFAULT FALSE;
    DECLARE v_id_tipe INT;
    DECLARE v_nama_tipe VARCHAR(30);
    DECLARE v_tarif DECIMAL(10,2);
    DECLARE v_tersedia INT;
    DECLARE v_terisi INT;
    DECLARE v_perawatan INT;

    DECLARE cur_tipe CURSOR FOR
        SELECT id_tipe, nama_tipe, tarif_per_hari FROM tipe_kandang;

    DECLARE CONTINUE HANDLER FOR NOT FOUND SET selesai = TRUE;

    DROP TEMPORARY TABLE IF EXISTS tmp_rekap_kandang;
    CREATE TEMPORARY TABLE tmp_rekap_kandang (
        tipe_kandang VARCHAR(30),
        tarif_harian DECIMAL(10,2),
        jumlah_tersedia INT,
        jumlah_terisi INT,
        jumlah_perawatan INT,
        pendapatan_harian_aktif DECIMAL(12,2)
    );

    OPEN cur_tipe;

    baca_loop: LOOP
        FETCH cur_tipe INTO v_id_tipe, v_nama_tipe, v_tarif;
        IF selesai THEN
            LEAVE baca_loop;
        END IF;

        SELECT COUNT(*) INTO v_tersedia
        FROM kandang
        WHERE id_tipe = v_id_tipe AND status = 'Tersedia';

        SELECT COUNT(*) INTO v_terisi
        FROM kandang
        WHERE id_tipe = v_id_tipe AND status = 'Terisi';

        SELECT COUNT(*) INTO v_perawatan
        FROM kandang
        WHERE id_tipe = v_id_tipe AND status = 'Perawatan';

        INSERT INTO tmp_rekap_kandang
        VALUES (v_nama_tipe, v_tarif, v_tersedia, v_terisi, v_perawatan, v_terisi * v_tarif);
    END LOOP;

    CLOSE cur_tipe;

    SELECT * FROM tmp_rekap_kandang;
    DROP TEMPORARY TABLE IF EXISTS tmp_rekap_kandang;
END //

-- 2. Demonstrasi WHILE Loop (rincian hari menginap per booking)
CREATE PROCEDURE simulasi_jadwal_menginap(
    IN id_booking_input INT
)
BEGIN
    DECLARE v_tgl_masuk DATE;
    DECLARE v_tgl_keluar DATE;
    DECLARE v_tgl_jalan DATE;
    DECLARE v_hari_ke INT DEFAULT 1;

    SELECT tgl_masuk, tgl_keluar INTO v_tgl_masuk, v_tgl_keluar
    FROM booking
    WHERE id_booking = id_booking_input;

    IF v_tgl_masuk IS NULL THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Booking tidak ditemukan';
    END IF;

    DROP TEMPORARY TABLE IF EXISTS tmp_jadwal_inap;
    CREATE TEMPORARY TABLE tmp_jadwal_inap (
        hari_ke INT,
        tanggal DATE,
        aktivitas VARCHAR(100)
    );

    SET v_tgl_jalan = v_tgl_masuk;

    WHILE v_tgl_jalan < v_tgl_keluar DO
        INSERT INTO tmp_jadwal_inap
        VALUES (
            v_hari_ke,
            v_tgl_jalan,
            CASE
                WHEN v_hari_ke = 1 THEN 'Check-in & Pemeriksaan Awal'
                ELSE 'Perawatan Harian & Pemberian Makan'
            END
        );

        SET v_tgl_jalan = DATE_ADD(v_tgl_jalan, INTERVAL 1 DAY);
        SET v_hari_ke = v_hari_ke + 1;
    END WHILE;

    SELECT * FROM tmp_jadwal_inap;
    DROP TEMPORARY TABLE IF EXISTS tmp_jadwal_inap;
END //

DELIMITER ;

-- ---------- Contoh pengujian ----------
-- CALL rekap_ketersediaan_kandang();
-- CALL simulasi_jadwal_menginap(6);