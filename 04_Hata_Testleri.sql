-- Testler kasıtlı olarak HATA döndürür. Her birini AYRI SEÇİP çalıştırın!
-- Üretim verisi değişmemeli. Test kayıtlarının tamamı geçersizdir.
USE PriceRadar_Teslim;

-- A: Negatif stok -> CHECK hatası (3819)
UPDATE MagazaUrunleri SET StokMiktari = -5 WHERE MagazaUrunID = 1;

-- B: Negatif fiyat -> CHECK hatası (3819)
INSERT INTO FiyatGecmisi (MagazaUrunID, Fiyat, Tarih)
VALUES (1, -100, '2026-12-16 00:00:00');

-- C: Var olmayan ürün -> FOREIGN KEY hatası (1452)
INSERT INTO MagazaUrunleri (MagazaID, UrunID, StokMiktari)
VALUES (1, 9999, 10);

-- D: Aynı mağaza-ürün yeniden ekleme -> UNIQUE hatası (1062)
INSERT INTO MagazaUrunleri (MagazaID, UrunID, StokMiktari)
VALUES (1, 1, 10);

-- E: Ürün adı boş -> NOT NULL hatası (1048)
INSERT INTO Urunler (UrunAdi, Model, MarkaID, KategoriID)
VALUES (NULL, 'Deneme', 1, 1);

-- F: Aynı tarihli fiyat kaydı -> UNIQUE hatası (1062)
INSERT INTO FiyatGecmisi (MagazaUrunID, Fiyat, Tarih)
VALUES (1, 100000, '2026-12-01 00:00:00');

-- Beklenen: 16 ürün, 40 teklif, 200 fiyat kaydı değişmez.
SELECT (SELECT COUNT(*) FROM Urunler) AS Urun,
       (SELECT COUNT(*) FROM MagazaUrunleri) AS Teklif,
       (SELECT COUNT(*) FROM FiyatGecmisi) AS FiyatKaydi;
