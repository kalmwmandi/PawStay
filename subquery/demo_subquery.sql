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
