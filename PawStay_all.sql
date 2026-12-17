-- PawStay: gabungan semua script (urutan sesuai README)


-- >>>>>>>>>> database/01_create_database.sql
-- =====================================================
-- PawStay - 01_create_database.sql
-- Fungsi : Membuat database PawStay lalu memilihnya
-- Cara   : jalankan sekali di awal (VS Code / terminal)
-- =====================================================

CREATE DATABASE IF NOT EXISTS pawstay;

USE pawstay;

DELIMITER ;


-- >>>>>>>>>> database/02_create_tables.sql
-- =====================================================
-- PawStay - 02_create_tables.sql
-- Fungsi : Membuat 13 tabel beserta PK, FK, dan relasinya
-- Catatan: Script ini aman dijalankan ulang. Tabel lama
--          dihapus dulu (urutan: anak -> induk), jadi data
--          yang ada di dalamnya ikut hilang.
-- =====================================================

USE pawstay;

-- ---------- Hapus tabel lama (urutan anak -> induk) ----------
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

-- ---------- 1. pemilik ----------
CREATE TABLE pemilik (
    id_pemilik    INT AUTO_INCREMENT PRIMARY KEY,
    nama_pemilik  VARCHAR(100) NOT NULL,
    no_hp         VARCHAR(15)  NOT NULL,
    alamat        VARCHAR(200),
    email         VARCHAR(100)
) ENGINE=InnoDB;

-- ---------- 2. hewan ----------
CREATE TABLE hewan (
    id_hewan       INT AUTO_INCREMENT PRIMARY KEY,
    id_pemilik     INT          NOT NULL,
    nama_hewan     VARCHAR(50)  NOT NULL,
    jenis_hewan    VARCHAR(20)  NOT NULL,
    ras            VARCHAR(50),
    umur_tahun     INT,
    berat_kg       DECIMAL(5,2),
    jenis_kelamin  VARCHAR(10)  NOT NULL,
    FOREIGN KEY (id_pemilik) REFERENCES pemilik(id_pemilik)
) ENGINE=InnoDB;

-- ---------- 3. tipe_kandang ----------
CREATE TABLE tipe_kandang (
    id_tipe         INT AUTO_INCREMENT PRIMARY KEY,
    nama_tipe       VARCHAR(30)   NOT NULL,
    ukuran          VARCHAR(30),
    tarif_per_hari  DECIMAL(10,2) NOT NULL
) ENGINE=InnoDB;

-- ---------- 4. kandang ----------
CREATE TABLE kandang (
    id_kandang     INT AUTO_INCREMENT PRIMARY KEY,
    nomor_kandang  VARCHAR(10) NOT NULL,
    id_tipe        INT         NOT NULL,
    status         VARCHAR(20) NOT NULL DEFAULT 'Tersedia',
    FOREIGN KEY (id_tipe) REFERENCES tipe_kandang(id_tipe)
) ENGINE=InnoDB;

-- ---------- 5. petugas ----------
CREATE TABLE petugas (
    id_petugas    INT AUTO_INCREMENT PRIMARY KEY,
    nama_petugas  VARCHAR(100) NOT NULL,
    jabatan       VARCHAR(50)  NOT NULL,
    no_hp         VARCHAR(15)
) ENGINE=InnoDB;

-- ---------- 6. dokter ----------
CREATE TABLE dokter (
    id_dokter        INT AUTO_INCREMENT PRIMARY KEY,
    nama_dokter      VARCHAR(100) NOT NULL,
    no_izin_praktik  VARCHAR(30)  NOT NULL
) ENGINE=InnoDB;

-- ---------- 7. booking ----------
-- id_petugas_checkin/checkout dan waktu_checkin/checkout boleh NULL
-- karena baru terisi saat proses check-in/check-out dilakukan.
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

-- ---------- 8. layanan ----------
CREATE TABLE layanan (
    id_layanan    INT AUTO_INCREMENT PRIMARY KEY,
    nama_layanan  VARCHAR(50)   NOT NULL,
    harga         DECIMAL(10,2) NOT NULL
) ENGINE=InnoDB;

-- ---------- 9. detail_layanan ----------
CREATE TABLE detail_layanan (
    id_detail   INT AUTO_INCREMENT PRIMARY KEY,
    id_booking  INT NOT NULL,
    id_layanan  INT NOT NULL,
    jumlah      INT NOT NULL DEFAULT 1,
    FOREIGN KEY (id_booking) REFERENCES booking(id_booking),
    FOREIGN KEY (id_layanan) REFERENCES layanan(id_layanan)
) ENGINE=InnoDB;

-- ---------- 10. vaksinasi ----------
CREATE TABLE vaksinasi (
    id_vaksinasi  INT AUTO_INCREMENT PRIMARY KEY,
    id_hewan      INT         NOT NULL,
    id_dokter     INT         NOT NULL,
    jenis_vaksin  VARCHAR(50) NOT NULL,
    tgl_vaksin    DATE        NOT NULL,
    FOREIGN KEY (id_hewan)  REFERENCES hewan(id_hewan),
    FOREIGN KEY (id_dokter) REFERENCES dokter(id_dokter)
) ENGINE=InnoDB;

-- ---------- 11. pemeriksaan ----------
CREATE TABLE pemeriksaan (
    id_pemeriksaan  INT AUTO_INCREMENT PRIMARY KEY,
    id_booking      INT  NOT NULL,
    id_dokter       INT  NOT NULL,
    tgl_periksa     DATE NOT NULL,
    catatan         TEXT,
    FOREIGN KEY (id_booking) REFERENCES booking(id_booking),
    FOREIGN KEY (id_dokter)  REFERENCES dokter(id_dokter)
) ENGINE=InnoDB;

-- ---------- 12. perawatan_harian ----------
-- Info makan dicatat di kolom catatan (kebutuhan nomor 17).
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

-- ---------- 13. pembayaran ----------
-- id_booking adalah PK sekaligus FK, jadi satu booking hanya
-- boleh punya satu record pembayaran (relasi 1:1).
-- tgl_bayar boleh NULL karena belum lunas berarti belum ada tanggal bayar.
CREATE TABLE pembayaran (
    id_booking    INT PRIMARY KEY,
    tgl_bayar     DATE,
    metode_bayar  VARCHAR(20),
    jumlah_bayar  DECIMAL(12,2) NOT NULL DEFAULT 0,
    status_bayar  VARCHAR(20)   NOT NULL DEFAULT 'Belum Lunas',
    FOREIGN KEY (id_booking) REFERENCES booking(id_booking)
) ENGINE=InnoDB;

DELIMITER ;


-- >>>>>>>>>> database/03_insert_dummy.sql
-- =====================================================
-- PawStay - 03_insert_dummy.sql
-- Fungsi : Mengisi data dummy ke 13 tabel
-- Catatan: Jalankan SETELAH 02_create_tables.sql.
--          Kalau mau mengulang, jalankan 02 lagi dulu
--          (tabel dikosongkan), baru jalankan 03 ini.
-- Tanggal acuan data: "hari ini" = 2026-12-08
-- =====================================================

USE pawstay;

-- ---------- 1. pemilik (6) ----------
INSERT INTO pemilik (id_pemilik, nama_pemilik, no_hp, alamat, email) VALUES
(1, 'Rina Putri',      '081234567801', 'Jl. Melati No. 5, Bandung',       'rina.putri@mail.com'),
(2, 'Budi Santoso',    '081234567802', 'Jl. Dago No. 21, Bandung',        'budi.santoso@mail.com'),
(3, 'Siti Rahmawati',  '081234567803', 'Jl. Cihampelas No. 10, Bandung',  'siti.rahma@mail.com'),
(4, 'Andi Pratama',    '081234567804', 'Jl. Setiabudi No. 77, Bandung',   'andi.pratama@mail.com'),
(5, 'Dewi Lestari',    '081234567805', 'Jl. Buah Batu No. 12, Bandung',   'dewi.lestari@mail.com'),
(6, 'Hendra Wijaya',   '081234567806', 'Jl. Riau No. 3, Bandung',         'hendra.w@mail.com');

-- ---------- 2. hewan (9) ----------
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

-- ---------- 3. tipe_kandang (3) ----------
INSERT INTO tipe_kandang (id_tipe, nama_tipe, ukuran, tarif_per_hari) VALUES
(1, 'Kecil',  '60x60x60 cm',    50000),
(2, 'Sedang', '80x80x80 cm',    75000),
(3, 'Besar',  '120x100x100 cm', 100000);

-- ---------- 4. kandang (8) ----------
-- Status sesuai booking: Terisi hanya untuk kandang yang sedang
-- dipakai booking berstatus Check-in (K01, K04, K06).
INSERT INTO kandang (id_kandang, nomor_kandang, id_tipe, status) VALUES
(1, 'K01', 1, 'Terisi'),
(2, 'K02', 1, 'Tersedia'),
(3, 'K03', 1, 'Perawatan'),
(4, 'K04', 2, 'Terisi'),
(5, 'K05', 2, 'Tersedia'),
(6, 'K06', 3, 'Terisi'),
(7, 'K07', 3, 'Tersedia'),
(8, 'K08', 3, 'Tersedia');

-- ---------- 5. petugas (3) ----------
INSERT INTO petugas (id_petugas, nama_petugas, jabatan, no_hp) VALUES
(1, 'Dewi Anggraini', 'Perawat Hewan',  '082111222301'),
(2, 'Agus Setiawan',  'Perawat Hewan',  '082111222302'),
(3, 'Rudi Hartono',   'Kepala Perawat', '082111222303');

-- ---------- 6. dokter (2) ----------
INSERT INTO dokter (id_dokter, nama_dokter, no_izin_praktik) VALUES
(1, 'drh. Anton Wijaya',   'SIPDH-2021-001'),
(2, 'drh. Sari Dewanti',   'SIPDH-2022-014');

-- ---------- 7. layanan (5) ----------
INSERT INTO layanan (id_layanan, nama_layanan, harga) VALUES
(1, 'Grooming',          75000),
(2, 'Vaksin',            120000),
(3, 'Antar-Jemput',      50000),
(4, 'Potong Kuku',       25000),
(5, 'Makanan Premium',   20000);

-- ---------- 8. booking (12) ----------
-- Variasi status:
--   Selesai  : 1, 2, 3, 4, 5
--   Check-in : 6, 7, 8   (sedang menginap)
--   Dipesan  : 9, 10, 11 (belum check-in)
--   Batal    : 12
-- Tidak ada booking aktif yang tanggalnya bentrok pada kandang yang sama.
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

-- ---------- 9. detail_layanan (11) ----------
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

-- ---------- 10. vaksinasi (7) ----------
-- Oreo, Coco, dan Simba sengaja belum punya riwayat vaksinasi.
INSERT INTO vaksinasi (id_vaksinasi, id_hewan, id_dokter, jenis_vaksin, tgl_vaksin) VALUES
(1, 1, 1, 'Rabies',      '2026-12-02'),
(2, 1, 2, 'F3 (Tricat)', '2026-06-15'),
(3, 3, 1, 'Rabies',      '2026-05-20'),
(4, 6, 2, 'DHPP',        '2026-08-10'),
(5, 4, 1, 'Rabies',      '2026-03-12'),
(6, 2, 2, 'F3 (Tricat)', '2026-09-01'),
(7, 5, 1, 'DHPP',        '2026-07-07');

-- ---------- 11. pemeriksaan (5) ----------
INSERT INTO pemeriksaan (id_pemeriksaan, id_booking, id_dokter, tgl_periksa, catatan) VALUES
(1, 1, 1, '2026-12-01', 'Sehat saat masuk, berat badan normal'),
(2, 2, 2, '2026-12-02', 'Sehat, disarankan banyak minum'),
(3, 4, 1, '2026-11-22', 'Sehat, nafsu makan baik'),
(4, 6, 2, '2026-12-06', 'Sehat, sedikit stres di hari pertama'),
(5, 7, 1, '2026-12-07', 'Kulit sedikit kemerahan, diberi salep');

-- ---------- 12. perawatan_harian (11) ----------
-- Info makan dicatat di kolom catatan.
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

-- ---------- 13. pembayaran (4) ----------
-- Hanya booking 1-4 yang sudah lunas.
-- Booking 5 (Selesai) belum dibayar; booking 6-12 belum ada record pembayaran.
INSERT INTO pembayaran (id_booking, tgl_bayar, metode_bayar, jumlah_bayar, status_bayar) VALUES
(1, '2026-12-04', 'Transfer', 345000, 'Lunas'),
(2, '2026-12-05', 'Tunai',    350000, 'Lunas'),
(3, '2026-11-18', 'E-Wallet', 175000, 'Lunas'),
(4, '2026-11-27', 'Transfer', 550000, 'Lunas');

DELIMITER ;


-- >>>>>>>>>> function/hitung_total_biaya.sql
-- =====================================================
-- PawStay - function/hitung_total_biaya.sql
-- Pemilik : Haykal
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

DELIMITER ;


-- >>>>>>>>>> trigger/status_kandang.sql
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
DELIMITER ;


-- >>>>>>>>>> subquery/demo_subquery.sql
-- =====================================================
-- PawStay - subquery/demo_subquery.sql
-- Pemilik : Haykal
-- Demonstrasi subquery (kebutuhan nomor 15 dan pendukung)
-- Jalankan setelah 01, 02, dan 03 di folder database.
-- =====================================================

USE pawstay;

-- 1) Subquery di WHERE (IN)
--    Tampilkan hewan yang memiliki riwayat vaksinasi.
SELECT id_hewan, nama_hewan, jenis_hewan
FROM hewan
WHERE id_hewan IN (SELECT id_hewan FROM vaksinasi);

-- 2) Subquery di SELECT (satu nilai per baris)
--    Tampilkan setiap hewan beserta jumlah vaksinasinya.
--    Hewan yang belum pernah divaksin tampil dengan nilai 0.
SELECT hewan.nama_hewan,
       (SELECT COUNT(*) FROM vaksinasi WHERE vaksinasi.id_hewan = hewan.id_hewan) AS jumlah_vaksin
FROM hewan;

-- 3) Subquery di WHERE (perbandingan dengan nilai agregat)
--    Tampilkan layanan yang harganya di atas rata-rata harga semua layanan.
SELECT nama_layanan, harga
FROM layanan
WHERE harga > (SELECT AVG(harga) FROM layanan);

DELIMITER ;


-- >>>>>>>>>> view/laporan_view.sql
-- =====================================================
-- PawStay - view/laporan_view.sql
-- Pemilik : Haykal
-- Kebutuhan nomor 20: tiga laporan dalam bentuk View
--   1) v_laporan_pemesanan       : daftar pemesanan lengkap
--   2) v_laporan_pendapatan      : pendapatan per bulan
--   3) v_laporan_hunian_kandang  : tingkat hunian kandang per tipe
-- Jalankan SETELAH database, tabel, data dummy, dan
-- function/hitung_total_biaya.sql (View 1 memakai function itu).
-- =====================================================

USE pawstay;

-- ---------- 1. Laporan pemesanan ----------
-- Total biaya diambil dari function hitungTotalBiaya (tidak dihitung ulang).
-- Booking yang belum punya record pembayaran ditampilkan "Belum Dibayar".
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

-- ---------- 2. Laporan pendapatan per bulan ----------
-- Hanya pembayaran berstatus Lunas yang dihitung sebagai pendapatan.
CREATE OR REPLACE VIEW v_laporan_pendapatan AS
SELECT YEAR(tgl_bayar)  AS tahun,
       MONTH(tgl_bayar) AS bulan,
       COUNT(*)         AS jumlah_transaksi,
       SUM(jumlah_bayar) AS total_pendapatan
FROM pembayaran
WHERE status_bayar = 'Lunas'
GROUP BY YEAR(tgl_bayar), MONTH(tgl_bayar)
ORDER BY tahun, bulan;

-- ---------- 3. Laporan tingkat hunian kandang ----------
-- Dihitung dari status kandang saat ini.
-- persen_hunian = kandang Terisi / seluruh kandang pada tipe itu x 100.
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

-- ---------- Contoh pemakaian ----------
SELECT * FROM v_laporan_pemesanan;
SELECT * FROM v_laporan_pendapatan;
SELECT * FROM v_laporan_hunian_kandang;

-- Contoh pengembangan (jalankan sendiri bila perlu):
--   Pendapatan satu bulan tertentu:
--     SELECT * FROM v_laporan_pendapatan WHERE tahun = 2026 AND bulan = 12;
--   Hunian seluruh kandang:
--     SELECT ROUND(SUM(kandang_terisi) * 100 / SUM(total_kandang), 2) AS persen_hunian_total
--     FROM v_laporan_hunian_kandang;

DELIMITER ;


-- >>>>>>>>>> procedure/fadhil/booking.sql
-- =====================================================
-- PawStay - procedure/fadhil/booking.sql
-- Pemilik : Fadhil
-- Kebutuhan nomor 8 & 9: Stored Procedure booking & validasi kondisional
--
-- Aturan validasi (IF ... THEN):
--   - Hewan harus terdaftar di tabel hewan
--   - Kandang harus terdaftar di tabel kandang
--   - Kandang tidak boleh berstatus 'Perawatan'
--   - Tidak bentrok dengan booking Dipesan/Check-in lain
--   - Tanggal keluar harus lebih besar dari tanggal masuk (tgl_keluar > tgl_masuk)
--   - Insert booking baru dengan tgl_booking = CURDATE() dan status_booking = 'Dipesan'
--   - Membuat booking tidak mengubah status kandang
-- Jalankan setelah 01, 02, 03, dan trigger/status_kandang.sql.
-- =====================================================

USE pawstay;

DROP PROCEDURE IF EXISTS tambah_booking;

DELIMITER //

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

    -- Validasi 1: Cek keberadaan hewan
    SELECT COUNT(*) INTO jumlah_hewan
    FROM hewan
    WHERE id_hewan = id_hewan_input;

    IF jumlah_hewan = 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Hewan tidak ditemukan';
    END IF;

    -- Validasi 2: Cek keberadaan & status kandang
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

    -- Validasi 3: Cek validitas tanggal menginap
    IF tgl_keluar_input <= tgl_masuk_input THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Tanggal keluar harus setelah tanggal masuk';
    END IF;

    -- Validasi 4: Cegah kandang dipesan ganda pada tanggal yang sama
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

    -- Simpan data booking baru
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

-- ---------- Contoh pengujian (jalankan manual, satu per satu) ----------
-- Uji gagal (semuanya harus error 1644):
--   CALL tambah_booking(999, 1, '2026-12-20', '2026-12-23');  -- hewan tidak ada
--   CALL tambah_booking(1, 999, '2026-12-20', '2026-12-23');  -- kandang tidak ada
--   CALL tambah_booking(1, 1, '2026-12-23', '2026-12-20');    -- tanggal keluar <= masuk
-- Uji berhasil (kandang tidak Perawatan dan tanggalnya kosong):
--   SELECT id_kandang, nomor_kandang, status FROM kandang WHERE status = 'Tersedia';
--   CALL tambah_booking(1, 7, '2026-12-20', '2026-12-23');
DELIMITER ;


-- >>>>>>>>>> procedure/fadhil/checkin.sql
-- =====================================================
-- PawStay - procedure/fadhil/checkin.sql
-- Pemilik : Fadhil
-- Kebutuhan nomor 10: Stored Procedure check-in hewan
--
-- Aturan:
--   - Booking harus ada dan berstatus 'Dipesan'
--   - Petugas check-in harus terdaftar di tabel petugas
--   - Kandang harus berstatus 'Tersedia'
--   - Yang diubah: id_petugas_checkin, waktu_checkin (NOW()),
--     status_booking menjadi 'Check-in'
-- Jalankan setelah 01, 02, 03, dan trigger/status_kandang.sql.
-- =====================================================

USE pawstay;

DROP PROCEDURE IF EXISTS checkin_booking;

DELIMITER //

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

-- ---------- Contoh pengujian (jalankan manual, satu per satu) ----------
-- Uji gagal (semuanya harus error 1644):
--   CALL checkin_booking(999, 1);  -- booking tidak ditemukan
--   CALL checkin_booking(6, 1);    -- booking sudah Check-in
--   CALL checkin_booking(5, 1);    -- booking sudah Selesai
--   CALL checkin_booking(9, 99);   -- petugas tidak ada
-- Uji berhasil (booking 9 di data dummy berstatus 'Dipesan'):
--   CALL checkin_booking(9, 1);
--   SELECT * FROM booking WHERE id_booking = 9;
DELIMITER ;


-- >>>>>>>>>> procedure/fadhil/demo_looping.sql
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
DELIMITER ;


-- >>>>>>>>>> procedure/luthfi/checkout.sql
-- =====================================================
-- PawStay - procedure/luthfi/checkout.sql
-- Pemilik : Luthfi
-- Kebutuhan nomor 11: proses check-out hewan
--
-- Aturan: - booking harus ada dan berstatus 'Check-in'
--         - petugas check-out harus ada di tabel petugas
--         - yang diubah: id_petugas_checkout, waktu_checkout (NOW()),
--           status_booking menjadi 'Selesai'
--         - status kandang TIDAK diubah di sini; itu tugas trigger
--           status kandang (kebutuhan nomor 12, Fadhil)
-- Jalankan setelah 01, 02, 03, dan function/hitung_total_biaya.sql
-- (procedure ini memanggil function hitungTotalBiaya).
-- =====================================================

USE pawstay;

DROP PROCEDURE IF EXISTS checkout_booking;

DELIMITER //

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

-- ---------- Contoh pengujian (jalankan manual, satu per satu) ----------
-- Uji gagal (semuanya harus error 1644):
--   CALL checkout_booking(999, 1);   -- booking tidak ditemukan
--   CALL checkout_booking(9, 1);     -- booking Dipesan, belum check-in
--   CALL checkout_booking(5, 1);     -- booking sudah Selesai
--   CALL checkout_booking(6, 99);    -- petugas tidak ada
-- Uji berhasil (booking 6 berstatus Check-in, total_biaya = 355000.00):
--   CALL checkout_booking(6, 1);
--   SELECT * FROM booking WHERE id_booking = 6;
-- Booking 6 hanya bisa di-check-out sekali. Untuk mengulang, kembalikan
-- data dummy (jalankan lagi 02_create_tables.sql dan 03_insert_dummy.sql).

DELIMITER ;


-- >>>>>>>>>> procedure/luthfi/pemeriksaan.sql
-- =====================================================
-- PawStay - procedure/luthfi/pemeriksaan.sql
-- Pemilik : Luthfi
-- Kebutuhan nomor 16: pencatatan pemeriksaan kesehatan hewan
--
-- Aturan: - booking harus ada dan berstatus 'Check-in'
--         - dokter harus ada di tabel dokter
--         - tanggal periksa tidak boleh sebelum tanggal check-in
-- Jalankan setelah 01, 02, dan 03 di folder database.
-- =====================================================

USE pawstay;

DROP PROCEDURE IF EXISTS tambah_pemeriksaan;

DELIMITER //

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

-- ---------- Contoh pengujian (jalankan manual, satu per satu) ----------
-- Uji gagal (semuanya harus error 1644):
--   CALL tambah_pemeriksaan(999, 1, '2026-12-08', 'Uji');   -- booking tidak ditemukan
--   CALL tambah_pemeriksaan(9, 1, '2026-12-08', 'Uji');     -- booking Dipesan
--   CALL tambah_pemeriksaan(8, 99, '2026-12-08', 'Uji');    -- dokter tidak ada
--   CALL tambah_pemeriksaan(8, 1, '2026-12-01', 'Uji');     -- sebelum check-in
-- Uji berhasil (booking 8 berstatus Check-in):
--   CALL tambah_pemeriksaan(8, 1, '2026-12-08', 'Sehat, nafsu makan baik');
--   SELECT * FROM pemeriksaan WHERE id_booking = 8;

DELIMITER ;


-- >>>>>>>>>> procedure/luthfi/perawatan_harian.sql
-- =====================================================
-- PawStay - procedure/luthfi/perawatan_harian.sql
-- Pemilik : Luthfi
-- Kebutuhan nomor 17: pencatatan perawatan harian hewan
--
-- Aturan: - booking harus ada dan berstatus 'Check-in'
--         - petugas harus ada di tabel petugas
--         - tanggal perawatan tidak boleh sebelum tanggal check-in
--         - info makan dicatat di kolom catatan, jadi catatan wajib diisi
-- Jalankan setelah 01, 02, dan 03 di folder database.
-- =====================================================

USE pawstay;

DROP PROCEDURE IF EXISTS catat_perawatan_harian;

DELIMITER //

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

-- ---------- Contoh pengujian (jalankan manual, satu per satu) ----------
-- Uji gagal (semuanya harus error 1644):
--   CALL catat_perawatan_harian(999, 1, '2026-12-09', 'Sehat', 'Makan 2x');   -- booking tidak ditemukan
--   CALL catat_perawatan_harian(9, 1, '2026-12-09', 'Sehat', 'Makan 2x');     -- booking Dipesan
--   CALL catat_perawatan_harian(7, 99, '2026-12-09', 'Sehat', 'Makan 2x');    -- petugas tidak ada
--   CALL catat_perawatan_harian(7, 2, '2026-12-09', 'Sehat', '');             -- catatan kosong
-- Uji berhasil (booking 7 berstatus Check-in):
--   CALL catat_perawatan_harian(7, 2, '2026-12-09', 'Sehat', 'Makan 2x, bermain aktif');
--   SELECT * FROM perawatan_harian WHERE id_booking = 7 ORDER BY tgl_perawatan;

DELIMITER ;


-- >>>>>>>>>> transaction/pembayaran.sql
-- =====================================================
-- PawStay - transaction/pembayaran.sql
-- Pemilik : Luthfi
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

DELIMITER ;
