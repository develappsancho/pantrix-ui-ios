Bir uygulamanın Pantrix'in olaylarını analitik ürününe bağladığı sınıf: `PantrixTheme(analytics:)`'e verilen bağlayıcı. Olayların hangi adla gittiği, ne zaman gönderildiği, ağ yokken ne olduğu ve içlerinde neyin asla bulunmadığı onun kararlarıdır. Bu sayfadaki bağlayıcı `ProductAnalytics`'tir, kodu son iki örneğin altındadır; Samples/PantrixAnalytics'teki örnek uygulama onun gibi birini bir ödeme ekranının altına koyar.

- **İzleme planı.** `TrackingPlan`, bir bileşenin etiketiyle ve eylemiyle anlatılan olaylara ürünün adlarını verir ve her birinin hangi değerleri taşıdığını söyler.
- **Genel olay.** Planın adlandırmadığı her olay tek bir `ui_interaction` olarak gider: bileşeni, eylemi, ekranı, etiketi ve Pantrix'in kendi değerleriyle. Uygulamanın bileşenlerine verdiği anahtarlar girmez.
- **İzin.** Kullanıcı evet demeden hiçbir olay toplanmaz; izin geri alınınca bekleyenler atılır.
- **Gönderim.** `track(_:)` olayı kuyruğa koyar ve döner. Olaylar paket paket ve ana aktörün dışında gider: paket dolunca, ilk olayı yeterince bekleyince ya da uygulama `flush()` deyince.
- **Ağ yokken.** Olaylar bekler; gönderim gittikçe uzayan aralıklarla yeniden denenir ve olaylar ürüne oldukları sırayla varır. Kuyruk dolunca en eskisi atılır.
- **Metin yok.** Yazılan bir metin hiçbir Pantrix olayına girmez, bağlayıcının gönderdiği hiçbir şeye de.

## AnalyticsConnectorPlan: İzleme planı
Planın adlandırdığı olaylar. Öde düğmesinin basışı `checkout_pay_tapped` olur ve yalnızca düğmenin türünü taşır. Kargo seçimi `shipping_chosen` olur ve seçilen kargonun anahtarını taşır: plan onun kişisel veri olmadığını söyler. Bir seçim yap ya da düğmeye bas: altta ürünün duyduğu olaylar yazar, en yenisi üstte.

## AnalyticsConnectorGenericEvent: Genel olay
Planın adlandırmadığı her olay `ui_interaction` olarak gider: bileşeni, eylemi, ekranı, etiketi ve Pantrix'in kendi değerleriyle, anahtarın açık olup olmadığı gibi. Plan boş: kargo seçiminin anahtarı girmez, uygulamanın anahtarıdır ve kişisel veri olabilir. Son düğmeye `tagKey` verilmedi: etiketi yoktur ve olayı, ekranın hangi düğmesi olduğunu söylemez.

## AnalyticsConnectorConsent: İzin
Kullanıcı evet demeden bağlayıcı hiçbir olayı toplamaz. Evet deyince olaylar kuyrukta bekler ve beşi dolunca, ilkinden bir dakika sonra ya da "Şimdi gönder"le gider. İzin geri alınınca bekleyenler atılır. Altta bağlayıcının günlüğü, en yenisi üstte.

## AnalyticsConnectorOffline: Ağ yokken
Örnek açılırken ağ kapalıdır. Düğmeye birkaç kez bas: üç olay bekleyince bir gönderim denenir, başaramaz ve bir, iki, dört, sonra her sekiz saniyede bir yeniden denenir. Kuyruk altı olay tutar, dolunca en eskisi atılır. Ağı aç: bekleyenler bir sonraki denemede, oldukları sırayla gider.
