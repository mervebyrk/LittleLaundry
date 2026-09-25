# Little Laundry

Little Laundry, çamaşır bakımını küçük dokunsal bulmacalara dönüştüren, dikey mobil ekran için tasarlanmış bir Godot oyun prototipidir.

## Oynanabilir ilk dilim

Mevcut prototip şu akışı baştan sona oynatır:

1. Kurumuş kahve lekesi için doğru iki aşamalı formülü seçme
2. Kıyafeti yıkamaya hazırlamak için ters çevirme
3. Beş parçayı Beyazlar, Renkliler ve Koyular sepetlerine ayırma
4. Sepetleri açıktan koyuya doğru sırayla yıkama
5. Parça bazlı teslim fişi ve ödeme

Yanlış karışımlar doz harcar; yanlış sepet ve yıkama sırası kalp düşürür. Oyun kuralları `little_laundry_oyun_akisi.docx` belgesindeki güncel tasarımdan alınmıştır.

## Çalıştırma

Godot 4.6 ile `project.godot` dosyasını açın veya:

```sh
/Applications/Godot.app/Contents/MacOS/Godot --path .
```

## Test

```sh
/Applications/Godot.app/Contents/MacOS/Godot --headless --path . --script tools/run_tests.gd
```

## Sonraki adımlar

- Gerçek kıyafet, leke ve ürün assetlerini sahnelere ayırmak
- Sürükle-bırak ve dokunsal geri bildirim eklemek
- Kurutma ve katlama mini oyunlarını eklemek
- Leke Atlası, Çamaşır Odası ve Temizlik Dolabı metası
- Kayıt sistemi ve mobil export profilleri

