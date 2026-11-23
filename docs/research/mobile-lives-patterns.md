# Mobil oyunlarda can yenilenmesi — 23 Kasım 2026

#60 / PR #61 için resmi destek kaynakları incelendi.

| Oyun | Resmi kaynağın doğruladığı | Kaynak |
|---|---|---|
| Candy Crush Saga | Başlangıçta5 can; her başarısız bölümde1 kayıp; ücretsiz1 can30 dakikada gelir. Üst haritadaki kalbe dokunmak can işlevlerine erişim yoludur. | [King: How do lives work?](https://candycrush.zendesk.com/hc/en-us/articles/360000750878-How-do-lives-work) |
| Royal Match | Standart kapasite5; her30 dakikada1 can; ana ekrandaki kalp simgesindeki sayı mevcut canı gösterir. | [Dream Games: Lives](https://dreamgames.helpshift.com/hc/en/3-royal-match/faq/5-lives/) |
| Toon Blast | Başlangıçta5 can; başarısız bölümde1 kayıp; her30 dakikada1 ücretsiz can. | [Peak: What are lives?](https://peakgames.helpshift.com/hc/en/4-toon-blast/faq/6-what-are-lives-hearts-and-how-do-i-get-them/) |

Bu sayfalar belirli bir “Dolu” etiketi veya geri sayımın piksel düzenini tarif
etmiyor. Aşağıdaki ekran düzeni LittleLaundry için tasarım kararıdır; kaynakta
görülmüş birebir arayüz gibi sunulmaz. Uygulama kapalıyken telafi ayrıntıları da
bu üç makaleyle doğrulanmış sayılmaz; bizde bu davranış mevcut zaman damgası
motoru ve kayıt testleriyle doğrulanır.

## Uygulanan kararlar

1. Mevcut5 kapasite ve30-dakika tek-can döngüsü korunur. Yeni boş sayacın0→5
   dolumu5×30=150 dakikadır; bu süre aritmetik çıkarımdır. İlk can oynama kapısını
   açar; tam dolum beklenmez.
2. Kalbin içinde yalnız mevcut can sayısı bulunur. Kapasite altında yanında saat
   simgesi+MM:SS ve ince yenilenme çubuğu; kapasitede yalnız Dolu vardır. Kullanıcı
   “Yeni can” metnini de istemediğinden başlıktaki açıklama kaldırıldı. Açıklama,
   bilgi panelinde tutulur; erişilebilir ad yenilenme süresini açık söyler.
3. Kalp48px dokunma hedefidir. Dokununca kısa Canlar paneli açılır: sayılı başlık,
   beş dolu/boş kalp, sıradaki canın büyük sayacı ve tek cümlelik30-dakika kuralı.
   Sayının yazıyla da verilmesi yalnız renge bağlılığı azaltır.
4. Panel0 canda bekleme,1–4 canda oynanabilirlik,5 canda doluluk gösterir. İlk can
   panel açıkken gelirse durum ve kalpler canlı değişir.5 canda yeni can sayacı yoktur.
5. Bilgi paneli cüzdan/stoğu değiştirmez. Ana ekrandaki0→1 canlı devam akışı,
   beklemiş fişi tekrar açmadan sıradaki sepete dönüş ve kayıt/kimlik koruması sürer.

Araştırma yenilenme ve sunum kapsamındadır. Oyunların bölüm başarısızlığına bağlı
can harcaması, LittleLaundry'nin mevcut kumaş/kalite kurallarına ayrıca taşınmadı.
Mevcut ödeme ve ücretsiz yardım akışları bu panelden etkilenmez.

## Doğrulama

Kaynaklara erişim23 Kasım 2026. Kod, model ve gerçek render/InputEvent sonuçları
`docs/testing/life-pattern-review/` içinde izlenir. Resmi belgeler ürün kuralının
kaynağıdır; yapılan native testler bu projedeki uygulamanın kanıtıdır. Fiziksel
telefon veya insan görünüm kabulü tamamlanmış sayılmaz.
