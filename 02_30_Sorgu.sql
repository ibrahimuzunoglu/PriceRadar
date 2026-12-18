-- PriceRadar: 30 numaralı SQL örneği.
-- 01_Kurulum.sql önce bir kez çalıştırılmalı.
-- 1-8 yalnızca geçici amaçlı deneme tablosunu değiştirir; sırasıyla çalıştırın.
USE PriceRadar_Teslim;

-- 01. CREATE TABLE, PRIMARY KEY: güvenli deneme tablosu
CREATE TABLE DemoUrun (DemoID INT PRIMARY KEY, UrunAdi VARCHAR(100) NOT NULL);

-- 02. ALTER TABLE ADD: yeni sütun
ALTER TABLE DemoUrun ADD Stok INT NOT NULL DEFAULT 0;

-- 03. INSERT INTO: deneme ürünü ekle
INSERT INTO DemoUrun (DemoID, UrunAdi, Stok) VALUES (1, 'Deneme ürün', 5);

-- 04. UPDATE: deneme stok miktarını değiştir
UPDATE DemoUrun SET Stok = 10 WHERE DemoID = 1;

-- 05. DELETE FROM: yalnızca deneme kaydını sil
DELETE FROM DemoUrun WHERE DemoID = 1;

-- 06. ALTER TABLE DROP COLUMN: deneme sütununu sil
ALTER TABLE DemoUrun DROP COLUMN Stok;

-- 07. RENAME TABLE: deneme tablosunu yeniden adlandır
RENAME TABLE DemoUrun TO DemoUrunArsiv;

-- 08. DROP TABLE: deneme tablosunu kaldır
DROP TABLE DemoUrunArsiv;

-- 09. SELECT *: bütün ürünler
SELECT * FROM Urunler;

-- 10. SELECT, AS, WHERE =: Apple ürün adları
SELECT UrunAdi AS Urun, Model AS Ozellik FROM Urunler WHERE MarkaID = 1;

-- 11. AND, OR, >, <, >=, <=: düşük ve orta stok aralıkları
SELECT * FROM MagazaUrunleri WHERE (StokMiktari > 0 AND StokMiktari < 10) OR (StokMiktari >= 20 AND StokMiktari <= 30);

-- 12. OR, !=: Apple dışındaki telefon veya tabletler
SELECT * FROM Urunler WHERE MarkaID != 1 AND (KategoriID = 1 OR KategoriID = 3);

-- 13. ORDER BY DESC, LIMIT: en yüksek stoklu 5 teklif
SELECT * FROM MagazaUrunleri ORDER BY StokMiktari DESC, MagazaUrunID ASC LIMIT 5;

-- 14. DISTINCT: marka ülkeleri
SELECT DISTINCT Ulke FROM Markalar ORDER BY Ulke ASC;

-- 15. BETWEEN: 10-30 bin TL arasında stoklu teklifler
SELECT UrunAdi, MagazaAdi, Fiyat FROM GuncelFiyatlar WHERE Fiyat BETWEEN 10000 AND 30000 AND StokMiktari > 0 ORDER BY Fiyat ASC;

-- 16. IN: üç markanın ürünleri
SELECT * FROM Urunler WHERE MarkaID IN (1, 2, 4);

-- 17. LIKE başlangıç: iPhone araması
SELECT * FROM Urunler WHERE UrunAdi LIKE 'iPhone%';

-- 18. LIKE bitiş ve içerik: Pro ile biten veya Samsung içerenler
SELECT * FROM Urunler WHERE UrunAdi LIKE '%Pro' OR UrunAdi LIKE '%Samsung%';

-- 19. LIKE _: ikinci harfi a olan ürünler
SELECT * FROM Urunler WHERE UrunAdi LIKE '_a%';

-- 20. NOT LIKE: iPhone dışındaki ürünler
SELECT * FROM Urunler WHERE UrunAdi NOT LIKE 'iPhone%';

-- 21. COUNT, SUM, AVG, MIN, MAX: stok istatistikleri
SELECT COUNT(*) AS TeklifSayisi, SUM(StokMiktari) AS ToplamStok,
       ROUND(AVG(StokMiktari),2) AS OrtalamaStok, MIN(StokMiktari) AS EnAz, MAX(StokMiktari) AS EnFazla
FROM MagazaUrunleri;

-- 22. GROUP BY, HAVING, WHERE: 5 üzeri stoklu teklif sunan mağazalar
SELECT MagazaAdi, COUNT(*) AS MevcutTeklifSayisi
FROM GuncelFiyatlar WHERE StokMiktari > 0
GROUP BY MagazaAdi HAVING COUNT(*) > 5 ORDER BY MevcutTeklifSayisi DESC;

-- 23. INNER JOIN: ürünlerin marka ve kategorileri
SELECT u.UrunAdi, m.MarkaAdi, k.KategoriAdi
FROM Urunler u INNER JOIN Markalar m ON u.MarkaID = m.MarkaID
INNER JOIN Kategoriler k ON u.KategoriID = k.KategoriID;

-- 24. LEFT JOIN: teklifi olmayan ürün dahil tüm ürünler
SELECT u.UrunAdi, mu.MagazaUrunID FROM Urunler u
LEFT JOIN MagazaUrunleri mu ON u.UrunID = mu.UrunID ORDER BY u.UrunID;

-- 25. RIGHT JOIN: ürünü olmayan mağaza dahil tüm mağazalar
SELECT m.MagazaAdi, mu.UrunID FROM MagazaUrunleri mu
RIGHT JOIN Magazalar m ON mu.MagazaID = m.MagazaID ORDER BY m.MagazaID;

-- 26. FULL OUTER JOIN eşdeğeri: teklifleri, boş ürün ve boş mağazayı birlikte göster
SELECT u.UrunAdi, m.MagazaAdi
FROM Urunler u LEFT JOIN MagazaUrunleri mu ON u.UrunID = mu.UrunID
LEFT JOIN Magazalar m ON mu.MagazaID = m.MagazaID
UNION ALL
SELECT u.UrunAdi, m.MagazaAdi
FROM MagazaUrunleri mu RIGHT JOIN Magazalar m ON mu.MagazaID = m.MagazaID
LEFT JOIN Urunler u ON mu.UrunID = u.UrunID
WHERE mu.MagazaUrunID IS NULL;

-- 27. ANA İŞLEV: iPhone 17 Pro güncel fiyat karşılaştırması
SELECT UrunAdi, Model, MagazaAdi, Fiyat, StokMiktari
FROM GuncelFiyatlar WHERE UrunID = 1 AND StokMiktari > 0
ORDER BY Fiyat ASC, MagazaAdi ASC;

-- 28. ANA İŞLEV: 30.000 TL bütçeyle her ürünün en düşük stoklu fiyatı
SELECT UrunAdi, MIN(Fiyat) AS EnUygunFiyat
FROM GuncelFiyatlar WHERE StokMiktari > 0 AND Fiyat <= 30000
GROUP BY UrunID, UrunAdi ORDER BY EnUygunFiyat ASC;

-- 29. ANA İŞLEV: bir mağazada fiyat geçmişi ve başlangıç fiyatına göre fark
SELECT g.UrunAdi, g.MagazaAdi, f.Tarih, f.Fiyat,
       f.Fiyat - ilk.Fiyat AS BaslangicaGoreFark
FROM FiyatGecmisi f INNER JOIN GuncelFiyatlar g ON f.MagazaUrunID = g.MagazaUrunID
INNER JOIN FiyatGecmisi ilk ON ilk.MagazaUrunID = f.MagazaUrunID
WHERE f.MagazaUrunID = 9 AND ilk.Tarih = (SELECT MIN(i.Tarih) FROM FiyatGecmisi i WHERE i.MagazaUrunID=f.MagazaUrunID)
ORDER BY f.Tarih ASC;

-- 30. ANA İŞLEV: her ürünün en ucuz mağazası ve fiyat farkı (eşit fiyatlar da görünür)
SELECT g.UrunAdi, g.MagazaAdi, g.Fiyat AS EnUygunFiyat,
       a.EnPahali - a.EnUcuz AS FiyatFarki
FROM GuncelFiyatlar g INNER JOIN (
    SELECT UrunID, MIN(Fiyat) AS EnUcuz, MAX(Fiyat) AS EnPahali
    FROM GuncelFiyatlar WHERE StokMiktari > 0 GROUP BY UrunID
) a ON g.UrunID = a.UrunID AND g.Fiyat = a.EnUcuz
WHERE g.StokMiktari > 0 ORDER BY g.UrunAdi ASC, g.MagazaAdi ASC;
