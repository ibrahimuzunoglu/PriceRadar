USE PriceRadar_Teslim;

-- ADIM 1: Aynı ürünün stokta olan güncel teklifleri (02'de 27. sorgu)
SELECT UrunAdi, Model, MagazaAdi, Fiyat, StokMiktari
FROM GuncelFiyatlar WHERE UrunID = 1 AND StokMiktari > 0
ORDER BY Fiyat ASC, MagazaAdi ASC;

-- ADIM 2: İlk satır en ucuz mağaza (başlangıçta Teknosa, 104999 TL)
SELECT UrunAdi, MagazaAdi, Fiyat
FROM GuncelFiyatlar
WHERE UrunID = 1 AND StokMiktari > 0
ORDER BY Fiyat ASC, MagazaAdi ASC LIMIT 1;

-- ADIM 3: 30.000 TL bütçeye uygun farklı ürünler (28. sorgu)
SELECT UrunAdi, MIN(Fiyat) AS EnUygunFiyat
FROM GuncelFiyatlar WHERE StokMiktari > 0 AND Fiyat <= 30000
GROUP BY UrunID, UrunAdi ORDER BY EnUygunFiyat ASC;

-- ADIM 4: Teknosa iPhone 17 Pro fiyat geçmişi
SELECT Tarih, Fiyat FROM FiyatGecmisi WHERE MagazaUrunID = 9 ORDER BY Tarih ASC;

-- ADIM 5: Canlı değişim. Bu BLOĞU birlikte çalıştırın.
-- İşlem sonunda ROLLBACK ile veri eski haline döner. COMMIT kullanmayın.
START TRANSACTION;
INSERT INTO FiyatGecmisi (MagazaUrunID, Fiyat, Tarih)
VALUES (1, 102999, '2026-12-15 23:59:59');
SELECT UrunAdi, MagazaAdi, Fiyat FROM GuncelFiyatlar
WHERE UrunID = 1 AND StokMiktari > 0
ORDER BY Fiyat ASC, MagazaAdi ASC LIMIT 1;
-- Beklenen: MediaMarkt 102999 TL
ROLLBACK;
-- Son kontrol (Teknosa 104999 TL):
SELECT UrunAdi, MagazaAdi, Fiyat FROM GuncelFiyatlar
WHERE UrunID = 1 AND StokMiktari > 0
ORDER BY Fiyat ASC, MagazaAdi ASC LIMIT 1;
