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
