-- ============================================================================
-- Berkas : p09_agregasi_25430098.sql
-- Basis  : toko_098
-- Mode   : ONLY_FULL_GROUP_BY aktif
-- ============================================================================

SET SESSION sql_mode = (
    SELECT CONCAT(@@sql_mode, IF(FIND_IN_SET('ONLY_FULL_GROUP_BY', @@sql_mode) = 0, ',ONLY_FULL_GROUP_BY', ''))
);

-- KI-M9-01: Rekap jumlah nota & total belanja per pelanggan
SELECT
    pl.id_pelanggan,
    pl.nama_lengkap,
    COUNT(DISTINCT p.id_pesanan) AS jumlah_nota,
    COALESCE(SUM(dp.subtotal_harga), 0) AS total_belanja
FROM pelanggan pl
LEFT JOIN pesanan p
    ON pl.id_pelanggan = p.id_pelanggan
LEFT JOIN detail_pesanan dp
    ON p.id_pesanan = dp.id_pesanan
GROUP BY pl.id_pelanggan, pl.nama_lengkap
ORDER BY total_belanja DESC;

-- KI-M9-02: Pelanggan dengan total belanja >= 150000 (HAVING)
SELECT
    pl.id_pelanggan,
    pl.nama_lengkap,
    COUNT(DISTINCT p.id_pesanan) AS jumlah_nota,
    SUM(dp.subtotal_harga) AS total_belanja
FROM pelanggan pl
JOIN pesanan p
    ON pl.id_pelanggan = p.id_pelanggan
JOIN detail_pesanan dp
    ON p.id_pesanan = dp.id_pesanan
GROUP BY pl.id_pelanggan, pl.nama_lengkap
HAVING SUM(dp.subtotal_harga) >= 150000
ORDER BY total_belanja DESC;

-- KI-M9-03: Ringkasan unit terjual & omzet per kategori
SELECT
    k.id_kategori,
    k.nama_kategori,
    SUM(dp.jumlah_beli) AS total_unit_terjual,
    SUM(dp.subtotal_harga) AS omzet_kategori
FROM kategori k
JOIN produk pr
    ON k.id_kategori = pr.id_kategori
JOIN varian_produk vp
    ON pr.id_produk = vp.id_produk
JOIN detail_pesanan dp
    ON vp.id_varian = dp.id_varian
GROUP BY k.id_kategori, k.nama_kategori
ORDER BY omzet_kategori DESC;

-- KI-M9-04: Ringkasan status pesanan & rata-rata total_harga
SELECT
    p.status_pesanan,
    COUNT(*) AS jumlah_pesanan,
    ROUND(AVG(p.total_harga), 2) AS rata_rata_total
FROM pesanan p
GROUP BY p.status_pesanan
ORDER BY jumlah_pesanan DESC;

-- KI-M9-05: Omzet per kategori dengan WITH ROLLUP
SELECT
    COALESCE(k.nama_kategori, 'TOTAL KESELURUHAN') AS kategori_ringkasan,
    SUM(dp.subtotal_harga) AS total_omzet
FROM kategori k
JOIN produk pr
    ON k.id_kategori = pr.id_kategori
JOIN varian_produk vp
    ON pr.id_produk = vp.id_produk
JOIN detail_pesanan dp
    ON vp.id_varian = dp.id_varian
GROUP BY k.nama_kategori WITH ROLLUP;