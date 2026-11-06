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

## Gerçek oyun bağlantısı

`GameState` her siparişe rastgele tohumdan bağımsız 128 bit kimlik verir. Tarif
bitince temizlenen leke, makine başlatılınca gerçekten seçilen program ve başarılı
kurutmada yöntem kaydedilir. Son katlamada tüm bakım kanıtları varsa nihai teslim
motora bir kez gönderilir; yalnız lekeyi temizlemek, yarım işi bırakmak veya geliştirici
ile aşama atlamak hedefi tamamlamaz. Kalite ve yardım kullanımı hedefi geçersiz kılmaz.

`chapter_summary(language)` mevcut ekranların ve sonraki bölüm haritasının ortak
okuma sözleşmesidir. Ana ekran kalan hedefi; teslim ekranı yeni bölüm ve hedef
sayacını gösterir. Hedef hesabı altın ödemesinden bağımsızdır.

Kayıt v8 mevcut bölüm snapshot'ını, sipariş kimliğini ve tamamlanmış bakım kanıtlarını
JSON'a ekler. JSON sayı dönüşümünde leke indeksleri doğrulanıp tam sayıya çevrilir.
Teslim öncesi/sonrası kayıt yüklemesi ilerleme ve tekrar sayım korumasını sürdürür.

## Ayrı maddelerde kalan kapsam

#3 açık bölüm havuzunu ve eksik hedeflere uygun sipariş üretimini uygulayacak. Mevcut
üretici ve eski sipariş sayısı tabanlı zorluk ayarları bu PR'da değiştirilmedi; bütün
ilerleme zinciri üretimde garanti edilmiş sayılmaz. #6 eski kayıtların haklarının
göçünü, kesintiye dayanıklı disk yazımını ve arşiv politikasını tamamlayacak. Mevcut
eski ekipman/ürün hakları bu değişiklikle yeniden kilitlenmez. #16 tam bölüm haritasını,
#19 genişletilmiş sonuç ekranını ele alacak. Tüm issue kabul maddeleri bu bağımlılıklar
ve debug araçları bitmeden tamamlandı işaretlenmez.

## Doğrulama

- `tools/test_chapter_progression.gd`: katalog ve saf hedef kuralları.
- `tools/test_chapter_delivery.gd`: gerçek GameState bakım/teslim işlemleriyle altı
  bölüm, düşük kalite/yardım, iptal, yanlış varyant, dev atlama, JSON devam ve tekrar olay.
- `tools/test_chapter_ui_playthrough.gd`: preview modunda gerçek fare girdileriyle
  ilk sipariş; görünür pencerede çalıştırılırsa ekran görüntülerini `/tmp/ll-chapter-playthrough`
  içine yazar. Kullanıcı kaydı okunmaz/yazılmaz; faz veya GameState kısa yolu kullanılmaz.
- `tools/run_tests.gd`: mevcut 37 regresyon paketi.
