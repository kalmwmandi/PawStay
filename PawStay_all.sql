CREATE DATABASE IF NOT EXISTS pawstay;

USE pawstay;

DELIMITER ;

USE pawstay;

DROP TABLE IF EXISTS pembayaran;
DROP TABLE IF EXISTS perawatan_harian;
DROP TABLE IF EXISTS pemeriksaan;
DROP TABLE IF EXISTS vaksinasi;
DROP TABLE IF EXISTS detail_layanan;
DROP TABLE IF EXISTS layanan;
DROP TABLE IF EXISTS booking;
DROP TABLE IF EXISTS dokter;
DROP TABLE IF EXISTS petugas;
DROP TABLE IF EXISTS kandang;
DROP TABLE IF EXISTS tipe_kandang;
DROP TABLE IF EXISTS hewan;
DROP TABLE IF EXISTS pemilik;

-- Fitur 01: Menyimpan data pemilik hewan
CREATE TABLE pemilik (
    id_pemilik    INT AUTO_INCREMENT PRIMARY KEY,
    nama_pemilik  VARCHAR(100) NOT NULL,
    no_hp         VARCHAR(15)  NOT NULL,
    alamat        VARCHAR(200),
    email         VARCHAR(100)
) ENGINE=InnoDB;

-- Fitur 02: Menyimpan data hewan
CREATE TABLE hewan (
    id_hewan       INT AUTO_INCREMENT PRIMARY KEY,
    id_pemilik     INT          NOT NULL,
    nama_hewan     VARCHAR(50)  NOT NULL,
    jenis_hewan    VARCHAR(20)  NOT NULL,
    ras            VARCHAR(50),
    umur_tahun     INT,
    berat_kg       DECIMAL(5,2),
    jenis_kelamin  VARCHAR(10)  NOT NULL,
    -- Fitur 03: Satu pemilik dapat memiliki banyak hewan
    FOREIGN KEY (id_pemilik) REFERENCES pemilik(id_pemilik)
) ENGINE=InnoDB;

-- Fitur 04: Menyimpan data kandang
CREATE TABLE tipe_kandang (
    id_tipe         INT AUTO_INCREMENT PRIMARY KEY,
    nama_tipe       VARCHAR(30)   NOT NULL,
    ukuran          VARCHAR(30),
    tarif_per_hari  DECIMAL(10,2) NOT NULL
) ENGINE=InnoDB;

-- Fitur 04: Menyimpan data kandang
CREATE TABLE kandang (
    id_kandang     INT AUTO_INCREMENT PRIMARY KEY,
    nomor_kandang  VARCHAR(10) NOT NULL,
    id_tipe        INT         NOT NULL,
    -- Fitur 06: Mencatat status kandang
    status         VARCHAR(20) NOT NULL DEFAULT 'Tersedia',
    FOREIGN KEY (id_tipe) REFERENCES tipe_kandang(id_tipe)
) ENGINE=InnoDB;

-- Fitur 05: Menyimpan data petugas
CREATE TABLE petugas (
    id_petugas    INT AUTO_INCREMENT PRIMARY KEY,
    nama_petugas  VARCHAR(100) NOT NULL,
    jabatan       VARCHAR(50)  NOT NULL,
    no_hp         VARCHAR(15)
) ENGINE=InnoDB;

-- Fitur 07: Menyimpan data dokter hewan
CREATE TABLE dokter (
    id_dokter        INT AUTO_INCREMENT PRIMARY KEY,
    nama_dokter      VARCHAR(100) NOT NULL,
    no_izin_praktik  VARCHAR(30)  NOT NULL
) ENGINE=InnoDB;

-- Fitur 08: Mencatat pemesanan penitipan
CREATE TABLE booking (
    id_booking           INT AUTO_INCREMENT PRIMARY KEY,
    id_hewan             INT         NOT NULL,
    id_kandang           INT         NOT NULL,
    tgl_booking          DATE        NOT NULL,
    tgl_masuk            DATE        NOT NULL,
    tgl_keluar           DATE        NOT NULL,
    id_petugas_checkin   INT,
    id_petugas_checkout  INT,
    waktu_checkin        DATETIME,
    waktu_checkout       DATETIME,
    status_booking       VARCHAR(20) NOT NULL DEFAULT 'Dipesan',
    FOREIGN KEY (id_hewan)            REFERENCES hewan(id_hewan),
    FOREIGN KEY (id_kandang)          REFERENCES kandang(id_kandang),
    FOREIGN KEY (id_petugas_checkin)  REFERENCES petugas(id_petugas),
    FOREIGN KEY (id_petugas_checkout) REFERENCES petugas(id_petugas)
) ENGINE=InnoDB;

-- Fitur 13: Menyimpan daftar layanan tambahan
CREATE TABLE layanan (
    id_layanan    INT AUTO_INCREMENT PRIMARY KEY,
    nama_layanan  VARCHAR(50)   NOT NULL,
    harga         DECIMAL(10,2) NOT NULL
) ENGINE=InnoDB;

-- Fitur 14: Satu pemesanan dapat memiliki banyak layanan
CREATE TABLE detail_layanan (
    id_detail   INT AUTO_INCREMENT PRIMARY KEY,
    id_booking  INT NOT NULL,
    id_layanan  INT NOT NULL,
    jumlah      INT NOT NULL DEFAULT 1,
    FOREIGN KEY (id_booking) REFERENCES booking(id_booking),
    FOREIGN KEY (id_layanan) REFERENCES layanan(id_layanan)
) ENGINE=InnoDB;

-- Fitur 15: Mencatat riwayat vaksinasi
CREATE TABLE vaksinasi (
    id_vaksinasi  INT AUTO_INCREMENT PRIMARY KEY,
    id_hewan      INT         NOT NULL,
    id_dokter     INT         NOT NULL,
    jenis_vaksin  VARCHAR(50) NOT NULL,
    tgl_vaksin    DATE        NOT NULL,
    FOREIGN KEY (id_hewan)  REFERENCES hewan(id_hewan),
    FOREIGN KEY (id_dokter) REFERENCES dokter(id_dokter)
) ENGINE=InnoDB;

-- Fitur 16: Mencatat pemeriksaan kesehatan
CREATE TABLE pemeriksaan (
    id_pemeriksaan  INT AUTO_INCREMENT PRIMARY KEY,
    id_booking      INT  NOT NULL,
    id_dokter       INT  NOT NULL,
    tgl_periksa     DATE NOT NULL,
    catatan         TEXT,
    FOREIGN KEY (id_booking) REFERENCES booking(id_booking),
    FOREIGN KEY (id_dokter)  REFERENCES dokter(id_dokter)
) ENGINE=InnoDB;

-- Fitur 17: Mencatat perawatan harian
CREATE TABLE perawatan_harian (
    id_perawatan   INT AUTO_INCREMENT PRIMARY KEY,
    id_booking     INT  NOT NULL,
    id_petugas     INT  NOT NULL,
    tgl_perawatan  DATE NOT NULL,
    kondisi        VARCHAR(50),
    catatan        TEXT,
    FOREIGN KEY (id_booking) REFERENCES booking(id_booking),
    FOREIGN KEY (id_petugas) REFERENCES petugas(id_petugas)
) ENGINE=InnoDB;

-- Fitur 19: Mencatat pembayaran
CREATE TABLE pembayaran (
    id_booking    INT PRIMARY KEY,
    tgl_bayar     DATE,
    metode_bayar  VARCHAR(20),
    jumlah_bayar  DECIMAL(12,2) NOT NULL DEFAULT 0,
    status_bayar  VARCHAR(20)   NOT NULL DEFAULT 'Belum Lunas',
    FOREIGN KEY (id_booking) REFERENCES booking(id_booking)
) ENGINE=InnoDB;

DELIMITER ;

USE pawstay;

INSERT INTO pemilik (id_pemilik, nama_pemilik, no_hp, alamat, email) VALUES
(1, 'Rina Putri',      '081234567801', 'Jl. Melati No. 5, Bandung',       'rina.putri@mail.com'),
(2, 'Budi Santoso',    '081234567802', 'Jl. Dago No. 21, Bandung',        'budi.santoso@mail.com'),
(3, 'Siti Rahmawati',  '081234567803', 'Jl. Cihampelas No. 10, Bandung',  'siti.rahma@mail.com'),
(4, 'Andi Pratama',    '081234567804', 'Jl. Setiabudi No. 77, Bandung',   'andi.pratama@mail.com'),
(5, 'Dewi Lestari',    '081234567805', 'Jl. Buah Batu No. 12, Bandung',   'dewi.lestari@mail.com'),
(6, 'Hendra Wijaya',   '081234567806', 'Jl. Riau No. 3, Bandung',         'hendra.w@mail.com');

INSERT INTO hewan (id_hewan, id_pemilik, nama_hewan, jenis_hewan, ras, umur_tahun, berat_kg, jenis_kelamin) VALUES
(1, 1, 'Mochi', 'Kucing', 'Persia',            2,  4.50, 'Betina'),
(2, 1, 'Luna',  'Kucing', 'Anggora',           1,  3.80, 'Betina'),
(3, 2, 'Rocky', 'Anjing', 'Golden Retriever',  3, 28.00, 'Jantan'),
(4, 3, 'Milo',  'Kucing', 'Domestik',          4,  4.20, 'Jantan'),
(5, 3, 'Bella', 'Anjing', 'Poodle',            2,  6.50, 'Betina'),
(6, 4, 'Max',   'Anjing', 'Husky',             5, 22.50, 'Jantan'),
(7, 5, 'Oreo',  'Kucing', 'Domestik',          1,  3.20, 'Jantan'),
(8, 5, 'Coco',  'Anjing', 'Pomeranian',        3,  3.80, 'Betina'),
(9, 6, 'Simba', 'Kucing', 'Maine Coon',        2,  6.80, 'Jantan');

INSERT INTO tipe_kandang (id_tipe, nama_tipe, ukuran, tarif_per_hari) VALUES
(1, 'Kecil',  '60x60x60 cm',    50000),
(2, 'Sedang', '80x80x80 cm',    75000),
(3, 'Besar',  '120x100x100 cm', 100000);

INSERT INTO kandang (id_kandang, nomor_kandang, id_tipe, status) VALUES
(1, 'K01', 1, 'Terisi'),
(2, 'K02', 1, 'Tersedia'),
(3, 'K03', 1, 'Perawatan'),
(4, 'K04', 2, 'Terisi'),
(5, 'K05', 2, 'Tersedia'),
(6, 'K06', 3, 'Terisi'),
(7, 'K07', 3, 'Tersedia'),
(8, 'K08', 3, 'Tersedia');

INSERT INTO petugas (id_petugas, nama_petugas, jabatan, no_hp) VALUES
(1, 'Dewi Anggraini', 'Perawat Hewan',  '082111222301'),
(2, 'Agus Setiawan',  'Perawat Hewan',  '082111222302'),
(3, 'Rudi Hartono',   'Kepala Perawat', '082111222303');

INSERT INTO dokter (id_dokter, nama_dokter, no_izin_praktik) VALUES
(1, 'drh. Anton Wijaya',   'SIPDH-2021-001'),
(2, 'drh. Sari Dewanti',   'SIPDH-2022-014');

INSERT INTO layanan (id_layanan, nama_layanan, harga) VALUES
(1, 'Grooming',          75000),
(2, 'Vaksin',            120000),
(3, 'Antar-Jemput',      50000),
(4, 'Potong Kuku',       25000),
(5, 'Makanan Premium',   20000);

INSERT INTO booking (id_booking, id_hewan, id_kandang, tgl_booking, tgl_masuk, tgl_keluar,
                     id_petugas_checkin, id_petugas_checkout, waktu_checkin, waktu_checkout, status_booking) VALUES
(1,  1, 1, '2026-11-25', '2026-12-01', '2026-12-04', 1, 2, '2026-12-01 09:00:00', '2026-12-04 16:00:00', 'Selesai'),
(2,  3, 6, '2026-11-26', '2026-12-02', '2026-12-05', 2, 1, '2026-12-02 10:00:00', '2026-12-05 15:30:00', 'Selesai'),
(3,  4, 2, '2026-11-10', '2026-11-15', '2026-11-18', 1, 1, '2026-11-15 09:30:00', '2026-11-18 14:00:00', 'Selesai'),
(4,  5, 4, '2026-11-20', '2026-11-22', '2026-11-27', 2, 2, '2026-11-22 10:15:00', '2026-11-27 16:30:00', 'Selesai'),
(5,  6, 7, '2026-11-28', '2026-11-30', '2026-12-03', 3, 3, '2026-11-30 11:00:00', '2026-12-03 15:00:00', 'Selesai'),
(6,  2, 1, '2026-12-03', '2026-12-06', '2026-12-10', 1, NULL, '2026-12-06 10:00:00', NULL, 'Check-in'),
(7,  8, 4, '2026-12-04', '2026-12-07', '2026-12-12', 2, NULL, '2026-12-07 14:00:00', NULL, 'Check-in'),
(8,  6, 6, '2026-12-04', '2026-12-07', '2026-12-11', 3, NULL, '2026-12-07 11:00:00', NULL, 'Check-in'),
(9,  1, 2, '2026-12-05', '2026-12-15', '2026-12-18', NULL, NULL, NULL, NULL, 'Dipesan'),
(10, 5, 5, '2026-12-06', '2026-12-20', '2026-12-27', NULL, NULL, NULL, NULL, 'Dipesan'),
(11, 3, 7, '2026-12-07', '2026-12-24', '2026-12-30', NULL, NULL, NULL, NULL, 'Dipesan'),
(12, 7, 3, '2026-11-28', '2026-12-10', '2026-12-12', NULL, NULL, NULL, NULL, 'Batal');

INSERT INTO detail_layanan (id_detail, id_booking, id_layanan, jumlah) VALUES
(1,  1,  1, 1),
(2,  1,  2, 1),
(3,  2,  3, 1),
(4,  3,  4, 1),
(5,  4,  1, 1),
(6,  4,  5, 5),
(7,  6,  1, 1),
(8,  6,  5, 4),
(9,  7,  3, 1),
(10, 9,  1, 1),
(11, 11, 3, 1);

INSERT INTO vaksinasi (id_vaksinasi, id_hewan, id_dokter, jenis_vaksin, tgl_vaksin) VALUES
(1, 1, 1, 'Rabies',      '2026-12-02'),
(2, 1, 2, 'F3 (Tricat)', '2026-06-15'),
(3, 3, 1, 'Rabies',      '2026-05-20'),
(4, 6, 2, 'DHPP',        '2026-08-10'),
(5, 4, 1, 'Rabies',      '2026-03-12'),
(6, 2, 2, 'F3 (Tricat)', '2026-09-01'),
(7, 5, 1, 'DHPP',        '2026-07-07');

INSERT INTO pemeriksaan (id_pemeriksaan, id_booking, id_dokter, tgl_periksa, catatan) VALUES
(1, 1, 1, '2026-12-01', 'Sehat saat masuk, berat badan normal'),
(2, 2, 2, '2026-12-02', 'Sehat, disarankan banyak minum'),
(3, 4, 1, '2026-11-22', 'Sehat, nafsu makan baik'),
(4, 6, 2, '2026-12-06', 'Sehat, sedikit stres di hari pertama'),
(5, 7, 1, '2026-12-07', 'Kulit sedikit kemerahan, diberi salep');

INSERT INTO perawatan_harian (id_perawatan, id_booking, id_petugas, tgl_perawatan, kondisi, catatan) VALUES
(1,  1, 1, '2026-12-01', 'Sehat', 'Makan 2x, habis'),
(2,  1, 2, '2026-12-02', 'Sehat', 'Makan 2x, minum banyak'),
(3,  1, 1, '2026-12-03', 'Sehat', 'Makan 2x, bermain aktif'),
(4,  2, 2, '2026-12-02', 'Sehat', 'Makan 2x, jalan pagi'),
(5,  2, 1, '2026-12-03', 'Sehat', 'Makan 2x, jalan sore'),
(6,  6, 1, '2026-12-06', 'Cemas', 'Makan 1x, belum nyaman'),
(7,  6, 2, '2026-12-07', 'Sehat', 'Makan 2x, mulai tenang'),
(8,  6, 1, '2026-12-08', 'Sehat', 'Makan 2x, habis'),
(9,  7, 2, '2026-12-07', 'Sehat', 'Makan 2x, aktif'),
(10, 7, 2, '2026-12-08', 'Sehat', 'Makan 2x, bermain'),
(11, 8, 3, '2026-12-07', 'Sehat', 'Makan 2x, jalan pagi');

INSERT INTO pembayaran (id_booking, tgl_bayar, metode_bayar, jumlah_bayar, status_bayar) VALUES
(1, '2026-12-04', 'Transfer', 345000, 'Lunas'),
(2, '2026-12-05', 'Tunai',    350000, 'Lunas'),
(3, '2026-11-18', 'E-Wallet', 175000, 'Lunas'),
(4, '2026-11-27', 'Transfer', 550000, 'Lunas');

DELIMITER ;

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

USE pawstay;

SELECT id_hewan, nama_hewan, jenis_hewan
FROM hewan
WHERE id_hewan IN (SELECT id_hewan FROM vaksinasi);

SELECT hewan.nama_hewan,
       (SELECT COUNT(*) FROM vaksinasi WHERE vaksinasi.id_hewan = hewan.id_hewan) AS jumlah_vaksin
FROM hewan;

SELECT nama_layanan, harga
FROM layanan
WHERE harga > (SELECT AVG(harga) FROM layanan);

DELIMITER ;

USE pawstay;

-- Fitur 20: Laporan pemesanan
CREATE OR REPLACE VIEW v_laporan_pemesanan AS
SELECT booking.id_booking,
       pemilik.nama_pemilik,
       hewan.nama_hewan,
       hewan.jenis_hewan,
       kandang.nomor_kandang,
       tipe_kandang.nama_tipe,
       booking.tgl_masuk,
       booking.tgl_keluar,
       booking.status_booking,
       hitungTotalBiaya(booking.id_booking) AS total_biaya,
       COALESCE(pembayaran.status_bayar, 'Belum Dibayar') AS status_bayar
FROM booking
JOIN hewan           ON booking.id_hewan = hewan.id_hewan
JOIN pemilik         ON hewan.id_pemilik = pemilik.id_pemilik
JOIN kandang         ON booking.id_kandang = kandang.id_kandang
JOIN tipe_kandang    ON kandang.id_tipe = tipe_kandang.id_tipe
LEFT JOIN pembayaran ON booking.id_booking = pembayaran.id_booking
ORDER BY booking.id_booking;

-- Fitur 20: Laporan pendapatan per periode
CREATE OR REPLACE VIEW v_laporan_pendapatan AS
SELECT YEAR(tgl_bayar)  AS tahun,
       MONTH(tgl_bayar) AS bulan,
       COUNT(*)         AS jumlah_transaksi,
       SUM(jumlah_bayar) AS total_pendapatan
FROM pembayaran
WHERE status_bayar = 'Lunas'
GROUP BY YEAR(tgl_bayar), MONTH(tgl_bayar)
ORDER BY tahun, bulan;

-- Fitur 20: Laporan tingkat hunian kandang
CREATE OR REPLACE VIEW v_laporan_hunian_kandang AS
SELECT tipe_kandang.nama_tipe,
       COUNT(*) AS total_kandang,
       SUM(CASE WHEN kandang.status = 'Terisi'    THEN 1 ELSE 0 END) AS kandang_terisi,
       SUM(CASE WHEN kandang.status = 'Tersedia'  THEN 1 ELSE 0 END) AS kandang_tersedia,
       SUM(CASE WHEN kandang.status = 'Perawatan' THEN 1 ELSE 0 END) AS kandang_perawatan,
       ROUND(SUM(CASE WHEN kandang.status = 'Terisi' THEN 1 ELSE 0 END) * 100 / COUNT(*), 2) AS persen_hunian
FROM kandang
JOIN tipe_kandang ON kandang.id_tipe = tipe_kandang.id_tipe
GROUP BY tipe_kandang.id_tipe, tipe_kandang.nama_tipe;

SELECT * FROM v_laporan_pemesanan;
SELECT * FROM v_laporan_pendapatan;
SELECT * FROM v_laporan_hunian_kandang;

DELIMITER ;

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

USE pawstay;

DROP PROCEDURE IF EXISTS checkin_booking;

DELIMITER //

-- Fitur 10: Mencatat check-in beserta petugas penerima
CREATE PROCEDURE checkin_booking(
    IN id_booking_input INT,
    IN id_petugas_input INT
)
BEGIN
    DECLARE status_booking_terpilih VARCHAR(20) DEFAULT NULL;
    DECLARE jumlah_petugas INT DEFAULT 0;
    DECLARE status_kandang_terpilih VARCHAR(20) DEFAULT NULL;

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

    SELECT kandang.status INTO status_kandang_terpilih
    FROM booking
    JOIN kandang ON booking.id_kandang = kandang.id_kandang
    WHERE booking.id_booking = id_booking_input;

    IF status_kandang_terpilih <> 'Tersedia' THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Kandang masih terisi atau sedang perawatan';
    END IF;

    UPDATE booking
    SET id_petugas_checkin = id_petugas_input,
        waktu_checkin = NOW(),
        status_booking = 'Check-in'
    WHERE id_booking = id_booking_input;

    SELECT booking.id_booking,
           hewan.nama_hewan,
           kandang.nomor_kandang,
           petugas.nama_petugas AS petugas_checkin,
           booking.waktu_checkin,
           booking.status_booking
    FROM booking
    JOIN hewan ON booking.id_hewan = hewan.id_hewan
    JOIN kandang ON booking.id_kandang = kandang.id_kandang
    JOIN petugas ON booking.id_petugas_checkin = petugas.id_petugas
    WHERE booking.id_booking = id_booking_input;
END //

DELIMITER ;

USE pawstay;

DROP PROCEDURE IF EXISTS rekap_ketersediaan_kandang;
DROP PROCEDURE IF EXISTS simulasi_jadwal_menginap;

DELIMITER //

CREATE PROCEDURE rekap_ketersediaan_kandang()
BEGIN
    DECLARE id_sekarang INT DEFAULT 1;
    DECLARE id_terakhir INT;

    SELECT MAX(id_tipe) INTO id_terakhir FROM tipe_kandang;

    WHILE id_sekarang <= id_terakhir DO
        SELECT tipe_kandang.nama_tipe,
               SUM(CASE WHEN kandang.status = 'Tersedia' THEN 1 ELSE 0 END) AS jumlah_tersedia,
               SUM(CASE WHEN kandang.status = 'Terisi' THEN 1 ELSE 0 END) AS jumlah_terisi,
               SUM(CASE WHEN kandang.status = 'Perawatan' THEN 1 ELSE 0 END) AS jumlah_perawatan
        FROM tipe_kandang
        JOIN kandang ON tipe_kandang.id_tipe = kandang.id_tipe
        WHERE tipe_kandang.id_tipe = id_sekarang
        GROUP BY tipe_kandang.nama_tipe;

        SET id_sekarang = id_sekarang + 1;
    END WHILE;
END //

CREATE PROCEDURE simulasi_jadwal_menginap(
    IN id_booking_input INT
)
BEGIN
    DECLARE tanggal_jalan DATE;
    DECLARE tanggal_keluar DATE;
    DECLARE hari INT DEFAULT 1;

    SELECT tgl_masuk, tgl_keluar INTO tanggal_jalan, tanggal_keluar
    FROM booking
    WHERE id_booking = id_booking_input;

    IF tanggal_jalan IS NULL THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Booking tidak ditemukan';
    END IF;

    WHILE tanggal_jalan < tanggal_keluar DO
        SELECT hari AS hari_ke, tanggal_jalan AS tanggal;

        SET tanggal_jalan = DATE_ADD(tanggal_jalan, INTERVAL 1 DAY);
        SET hari = hari + 1;
    END WHILE;
END //

DELIMITER ;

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

USE pawstay;

DROP PROCEDURE IF EXISTS tambah_pemeriksaan;

DELIMITER //

-- Fitur 16: Mencatat pemeriksaan kesehatan
CREATE PROCEDURE tambah_pemeriksaan(
    IN id_booking_input INT,
    IN id_dokter_input INT,
    IN tgl_periksa_input DATE,
    IN catatan_input TEXT
)
BEGIN
    DECLARE status_booking_terpilih VARCHAR(20) DEFAULT NULL;
    DECLARE tgl_checkin_terpilih DATE DEFAULT NULL;
    DECLARE jumlah_dokter INT DEFAULT 0;

    SELECT booking.status_booking, DATE(booking.waktu_checkin)
    INTO status_booking_terpilih, tgl_checkin_terpilih
    FROM booking
    WHERE booking.id_booking = id_booking_input;

    IF status_booking_terpilih IS NULL THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Booking tidak ditemukan';
    END IF;

    IF status_booking_terpilih <> 'Check-in' THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Pemeriksaan hanya bisa untuk hewan yang sedang Check-in';
    END IF;

    SELECT COUNT(*) INTO jumlah_dokter
    FROM dokter
    WHERE dokter.id_dokter = id_dokter_input;

    IF jumlah_dokter = 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Dokter tidak ditemukan';
    END IF;

    IF tgl_periksa_input < tgl_checkin_terpilih THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Tanggal periksa tidak boleh sebelum tanggal check-in';
    END IF;

    INSERT INTO pemeriksaan (id_booking, id_dokter, tgl_periksa, catatan)
    VALUES (id_booking_input, id_dokter_input, tgl_periksa_input, catatan_input);

    SELECT pemeriksaan.id_pemeriksaan,
           pemeriksaan.id_booking,
           dokter.nama_dokter,
           pemeriksaan.tgl_periksa,
           pemeriksaan.catatan
    FROM pemeriksaan
    JOIN dokter ON pemeriksaan.id_dokter = dokter.id_dokter
    WHERE pemeriksaan.id_pemeriksaan = LAST_INSERT_ID();
END //

DELIMITER ;

USE pawstay;

DROP PROCEDURE IF EXISTS catat_perawatan_harian;

DELIMITER //

-- Fitur 17: Mencatat perawatan harian
CREATE PROCEDURE catat_perawatan_harian(
    IN id_booking_input INT,
    IN id_petugas_input INT,
    IN tgl_perawatan_input DATE,
    IN kondisi_input VARCHAR(50),
    IN catatan_input TEXT
)
BEGIN
    DECLARE status_booking_terpilih VARCHAR(20) DEFAULT NULL;
    DECLARE tgl_checkin_terpilih DATE DEFAULT NULL;
    DECLARE jumlah_petugas INT DEFAULT 0;

    SELECT booking.status_booking, DATE(booking.waktu_checkin)
    INTO status_booking_terpilih, tgl_checkin_terpilih
    FROM booking
    WHERE booking.id_booking = id_booking_input;

    IF status_booking_terpilih IS NULL THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Booking tidak ditemukan';
    END IF;

    IF status_booking_terpilih <> 'Check-in' THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Perawatan harian hanya bisa untuk hewan yang sedang Check-in';
    END IF;

    SELECT COUNT(*) INTO jumlah_petugas
    FROM petugas
    WHERE petugas.id_petugas = id_petugas_input;

    IF jumlah_petugas = 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Petugas tidak ditemukan';
    END IF;

    IF tgl_perawatan_input < tgl_checkin_terpilih THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Tanggal perawatan tidak boleh sebelum tanggal check-in';
    END IF;

    IF catatan_input IS NULL OR TRIM(catatan_input) = '' THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Catatan (info makan) wajib diisi';
    END IF;

    INSERT INTO perawatan_harian (id_booking, id_petugas, tgl_perawatan, kondisi, catatan)
    VALUES (id_booking_input, id_petugas_input, tgl_perawatan_input, kondisi_input, catatan_input);

    SELECT perawatan_harian.id_perawatan,
           perawatan_harian.id_booking,
           petugas.nama_petugas,
           perawatan_harian.tgl_perawatan,
           perawatan_harian.kondisi,
           perawatan_harian.catatan
    FROM perawatan_harian
    JOIN petugas ON perawatan_harian.id_petugas = petugas.id_petugas
    WHERE perawatan_harian.id_perawatan = LAST_INSERT_ID();
END //

DELIMITER ;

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
