# Bölüm/hedef altyapısı — #2

Bu modül `scripts/chapter_progression.gd` içinde ekonomiden bağımsız bir reducer'dır.
Altı bölümde tamamlanan belirli sipariş içeriklerini izler. Altın/kalite/yardım bilgisi
hedef şartı değildir. Verilen teslim gerçek ve nihai olmalıdır; UI bu metoda doğrudan
müşteri kartı veya ödeme olayı göndermez.

## Teslim sözleşmesi

```json
{
  "job_id": "kalici-benzersiz-siparis-id",
  "kind": "main",
  "status": "delivered",
  "pieces": [
    {
      "garment": "white_shirt",
      "recipe": "coffee:dried",
      "fabric": "cotton",
      "group": "white",
      "program": "normal",
      "dry_method": "sun"
    }
  ]
}
```

Filtreler aynı parçada eşleşir; bir parçanın tarifi diğerinin kumaşıyla birleştirilmez.
Gerçek program/kurutma bilgisi teslim entegrasyonu tarafından tamamlanan adımdan
oluşturulmalıdır; oyuncunun seçmediği varsayılan bir başarı olayı uydurulmamalıdır.

- Her job_id bir kez işlenir; bir teslim mevcut bölümdeki birkaç farklı hedefi bitirebilir.
- Son hedef bir sonraki bölümü açar; aynı teslim yeni açtığı bölümde tekrar sayılmaz.
- Yan iş, satın alma, iptal veya devam eden sipariş ana teslim yerine geçmez.
- `summary("tr"/"en")` mevcut bölüm/hedeflerin gerçek tamamlanma sayılarını verir.
- `available("products"/"garments"/"recipes")` açık bölümlerin birikimli erişimidir.
- `validation_errors()` tariflerin gereken giysi/ürünlerini aynı veya önceki bölümde
  bulduğunu ve stable ID'leri kontrol eder.
- Snapshot yöntemleri sadece bellek sözleşmesidir; disk kaydı değildir. Bilinmeyen
  katalog sürümü mevcut durumu silmeden reddedilir. Gelecekteki bölümün bozuk ilerlemesi
  sırayı atlatmaz. İşlenen kimliklerin arşiv/göç politikası #6'da ele alınmalıdır.

## Bu PR'ın sınırı

#2'nin katalog ve hedef motoru hazırdır. Eski sipariş sayısı aşamaları bu pakette
silinmez: #3 üretici ve gerçek teslim entegrasyonunu değiştirir, #6 disk kaydı/eski
haklar/göç davranışını ekler. #16 harita ve #19 sonuç ekranı bu API'yi kullanacaktır.
Bu bağımlılıklar bitmeden #2'nin bütün kabul maddeleri veya release tamamlandı sayılmaz.

Dev hedef atlama ve tüm uygulamadaki erişim tüketicileri entegrasyon işi sırasında
bağlanmalıdır; şu an işleyen oyunda yeni bölüm UI'sı gösterilmez.
