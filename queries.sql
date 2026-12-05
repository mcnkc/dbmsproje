-- ÖRNEK SELECT SORGULARI
-- setup.sql ve mock.sql çalıştırıldıktan sonra kullanın.
USE oyundatabase;

-- Tüm oyunları listeler (Witcher 3, Elden Ring, Stardew Valley, Zelda, Baldur's Gate 3)
SELECT * FROM games;

-- Satılan ürünleri listeler (SKU, fiyat, stok; örn. WITCHER3-PC-COMP = 39.99)
SELECT * FROM products;

-- Müşterileri listeler (Ada Yılmaz, Deniz Kaya)
SELECT * FROM customers;

-- Siparişleri listeler (Ada'nın Completed durumundaki örnek siparişi)
SELECT * FROM sales_orders;

-- Sipariş kalemlerini listeler (örnek siparişte 1 adet Witcher 3 Complete Edition)
SELECT * FROM order_items;
