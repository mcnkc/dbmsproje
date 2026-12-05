# Oyun Mağazası DBMS

Microsoft SQL Server üzerinde çalışan ilişkisel bir oyun mağazası veritabanı projesi.

Katalog (oyunlar, geliştiriciler, yayıncılar, platformlar, türler, yaş sınıflandırmaları), ürün stok/fiyat, puanlar, müşteriler ve sipariş akışını modeller.

**Ekip:** [Mustafa Can Keçe](https://github.com/mcnkc) · [Efe Çörtoğlu](https://github.com/efecrtgl) · [Kaan Aslan](https://github.com/kaanaslan60outlook-bit)

## Gereksinimler

- Microsoft SQL Server 2019+
- `sqlcmd` veya SQL Server Management Studio (SSMS)

## Dosya yapısı

| Dosya | Açıklama |
|-------|----------|
| `setup.sql` | Veritabanı ve 16 tablo şeması |
| `mock.sql` | Örnek INSERT verileri |
| `queries.sql` | Örnek SELECT sorguları |

## Kurulum

Sırayla çalıştırın:

```sh
sqlcmd -S localhost -E -i setup.sql
sqlcmd -S localhost -E -i mock.sql
sqlcmd -S localhost -E -i queries.sql
```

SQL Server Authentication kullanıyorsanız `-E` yerine `-U kullanici` yazın. SSMS ile açıp her dosyayı sırayla Execute etmeniz de yeterli.

> `setup.sql` boş/yeni bir ortam için tasarlanmıştır. Tekrar çalıştırmadan önce veritabanını silip yeniden oluşturun.

## Tablolar

1. `developers` — geliştiriciler  
2. `publishers` — yayıncılar  
3. `games` — oyunlar  
4. `game_developers` — oyun–geliştirici ilişkisi  
5. `game_publishers` — oyun–yayıncı ilişkisi  
6. `platforms` — platformlar (PC, konsol, handheld…)  
7. `genres` — türler  
8. `game_genres` — oyun–tür ilişkisi  
9. `rating_systems` — PEGI / ESRB sistemleri  
10. `age_ratings` — yaş kodları  
11. `game_age_ratings` — oyun–yaş ilişkisi  
12. `products` — satılan ürünler (SKU, fiyat, stok)  
13. `game_scores` — puanlar (ör. Metacritic)  
14. `customers` — müşteriler  
15. `sales_orders` — siparişler  
16. `order_items` — sipariş kalemleri  

Ödeme bilgisi modele dahil değildir. Sipariş kalemindeki `unit_price`, katalog fiyatı değişse bile geçmiş siparişi korur.

## Örnek veri

Mock veride Witcher 3, Elden Ring, Stardew Valley, Zelda BOTW ve Baldur's Gate 3 ile Ada Yılmaz’ın tamamlanmış bir siparişi bulunur. Detaylar için `mock.sql` ve `queries.sql` dosyalarına bakın.

## Lisans

Eğitim / ders projesi.
