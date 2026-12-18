USE PriceRadar_Teslim;

-- A: Negatif stok -> CHECK hatası
UPDATE MagazaUrunleri SET StokMiktari = -5 WHERE MagazaUrunID = 1;

-- B: Negatif fiyat -> CHECK hatası
INSERT INTO FiyatGecmisi (MagazaUrunID, Fiyat, Tarih)
VALUES (1, -100, '2026-12-16 00:00:00');

-- C: Var olmayan ürün -> FOREIGN KEY hatası
INSERT INTO MagazaUrunleri (MagazaID, UrunID, StokMiktari)
VALUES (1, 9999, 10);

-- D: Aynı mağaza-ürün yeniden ekleme -> UNIQUE hatası
INSERT INTO MagazaUrunleri (MagazaID, UrunID, StokMiktari)
VALUES (1, 1, 10);

-- E: Ürün adı boş -> NOT NULL hatası
INSERT INTO Urunler (UrunAdi, Model, MarkaID, KategoriID)
VALUES (NULL, 'Deneme', 1, 1);

-- F: Aynı tarihli fiyat kaydı -> UNIQUE hatası
INSERT INTO FiyatGecmisi (MagazaUrunID, Fiyat, Tarih)
VALUES (1, 100000, '2026-12-01 00:00:00');

-- Beklenen: 16 ürün, 40 teklif, 200 fiyat kaydı değişmez.
SELECT (SELECT COUNT(*) FROM Urunler) AS Urun,
       (SELECT COUNT(*) FROM MagazaUrunleri) AS Teklif,
       (SELECT COUNT(*) FROM FiyatGecmisi) AS FiyatKaydi;
