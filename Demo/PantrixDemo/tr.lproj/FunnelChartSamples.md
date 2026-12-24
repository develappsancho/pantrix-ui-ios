Gittikçe daha azının geçtiği bir yolun aşamalarını gösteren grafik: aşamalar alt alta durur ve her biri, ona ulaşanların sayısı kadar geniştir. Ötekilerin nerede kaybedildiğini gösterir: ziyaret edenlerden üye olanlar, üye olanlardan deneyenler, deneyenlerden ödeyenler.

- **Biçim.** En büyük aşama grafik kadar geniştir; her aşama, kendinden sonrakinin genişliğine doğru daralır ve aşamalar tek bir huni oluşturur. Sonuncu genişliğini korur. Kendinden öncekinden büyük olan aşama daralmaz, genişler: grafik kendisine verileni çizer. `shape: .bars` her aşamayı değeri kadar geniş bir çubuk olarak çizer; `orientation: .horizontal` aşamaları satırların başladığı yandan yan yana dizer, her biri değeri kadar yüksektir. `.steps` çubukları grafiğin bir kenarına oturtur: yan yanayken altına, alt alta dururken satırların başladığı kenara.
- **Kayıp.** Çubuklarla çizilen bir huni `loss` (`PantrixFunnelLoss`) ile her aşamanın bir öncekine göre kaybettiğini gösterir: aşamanın çubuğunun arkasında bir önceki aşama kadar bir kutu, verilmezse tehlike rolünün soluk dolgusunda, kaç kişinin kaybedildiği sığıyorsa içinde: oturan bir çubuğun üstünde kutunun tepesinde. Sayıyı `format` kendi biçimiyle, `countColor` ve `countWeight` kendi rengi ve kalınlığıyla yazar. Oturan çubukların ve üstlerindeki kayıpların yalnızca boşta kalan ucu yuvarlanır ve çubuklar eksenin renginde bir çizginin üstünde durur.
- **Aşamanın başı ve ayağı.** `stageHead` ve `stageFoot` uygulamanın kendi parçasını bir aşamanın iki ucuna, çizimin dışına koyar: yan yanayken sütunun üstüne ve altına, alt alta dururken satırın önüne ve arkasına. Dışa aktarılan dosyada yer almazlar.
- **Yazılar.** Aşamanın adı ve değeri içine yazılır; değerin yanında payı durur: ilk aşamaya göre, bir öncekine göre ya da ikisi (`rate`). Yazısına dar gelen aşamanın adı ve değeri yanına, yatay hunide altına yazılır; ikisine de yer yoksa yalnızca adı kalır. `labels: nil` hiçbir şey yazmaz.
- **Gösterilen aşama.** Dokunulan ya da bir iPad'in imlecinin satırında durduğu aşama bir halkayla işaretlenir ve tooltip onun adını, değerini ve payını yazar. Klavye bağlıyken oklar aşamadan aşamaya geçer: yukarı ve aşağı, yatay hunide sağ ve sol.
- **Renkler.** Her aşama, sırasına göre temanın grafik renklerinden birini alır; `PantrixFunnelStage`'in `color`'ı bir aşamaya kendi rengini verir.
- **VoiceOver.** Önce grafiğin `accessibilityLabel`'ı, sonra sırasıyla her aşama: adı, değeri ve payları. İlk aşamaya göre pay tek başına yazılıyorsa çıplak okunur, öbür durumlarda her pay neyin payı olduğuyla.
- **Dışa aktarma.** `export` grafiğin üstüne bir düğme koyar: grafik ekrandaki hâliyle, gösterilen yer ve tooltip olmadan, PNG, SVG ya da PDF dosyası olarak üretilir ve uygulamaya verilir.
- **Otomasyon.** Grafik `Funnel_<tagKey>`, bir aşama `Funnel_<tagKey>.Stage_<numara>` olarak etiketlenir. Bir aşamaya basış, aşamanın anahtarıyla bir `select` olayı olarak bildirilir.

## FunnelChartPlain: Ziyaretten ödemeye
En yalın hâli: sırasıyla verilen aşamalar. Her aşamanın anahtarı, adı ve değeri vardır.

Bir aşamaya dokun ya da iPad'in imlecini satırına getir: aşama halkalanır ve tooltip değerini, ilk aşamaya göre payıyla birlikte yazar.

## FunnelChartShape: Biçim ve yön
Aşamaların biçimi ve yönü. "Çubuk" her aşamayı değeri kadar geniş bir çubuk olarak çizer (`shape: .bars`), "Adım" bu çubukları grafiğin bir kenarına oturtur (`.steps`); anahtarı çevir: aşamalar yan yana durur (`orientation: .horizontal`), her biri değeri kadar yüksek. Klavyede oklar o zaman sağa ve sola gider.

## FunnelChartSteps: Adımlar ve kayıplar
Bir ürünün hunisi böyle okunur: adımlar yan yana, grafiğin altına oturmuş çubuklar (`.steps`), her biri girenlerin ne kadarının oraya ulaştığı kadar yüksek. `loss` her adımın bir öncekine göre kaybettiğini çubuğun üstüne, kesikli kenarlı soluk bir kutu olarak koyar ve sığıyorsa kaç kişinin düştüğünü kutunun tepesine yazar: burada kısa ve işaretli (`format`), tehlike renginde (`countColor`) ve kalın (`countWeight`). Her sütunun yalnızca üst ucu yuvarlak, ve hepsi eksen renginde bir çizginin üstünde durur.

`stageHead` her adımın sütununun üstüne o adıma ulaşanların sayısını ve payını, `stageFoot` altına adımın numarasını ve adını yazar: ikisi de grafiğin etiket rengini ve yazısını alır, isteyen kendi rengini seçer. Grafik onlara yer açar.

## FunnelChartRates: Dönüşüm oranları
Dönüşüm oranları (`rate`). "İlkine göre" her aşamanın ilk aşamadaki payını, "Öncekine göre" bir önceki aşamaya ulaşanların ne kadarının bu aşamaya geçtiğini, "İkisi" ikisini birden yazar. Aşamanın üstünde paylar yalın durur, ikisi bir noktayla ayrılır; tooltip ve VoiceOver her payın neye göre olduğunu söyler.

## FunnelChartLabels: Kısa yazılan değerler
Büyük sayılar kısa yazılır (`PantrixChartDataLabels`'ın `format`'ı): aşamaların içinde yer kalır. Anahtarı çevir: yazılar kalkar (`labels: nil`) ve değerler yalnızca tooltip'te ve VoiceOver'da durur.

## FunnelChartPress: Bir aşamaya basmak
Bir basış, aşamayı alır: anahtarı `series`'inde, adı `name`'inde, değeri `value`'sunda, grafiğin yazdığı metin `text`'indedir. Bir aşamaya bas: kartın "Son olay" satırı basılanı yazar.

## FunnelChartWidening: Genişleyen bir aşama
Bir aşama kendinden öncekinden büyük olabilir: aranan kişiler, başvuranlardan çok. Grafik sırayı da sayıyı da değiştirmez; o aşama daralmak yerine genişler ve payı yüzde yüzü geçer.

Son aşama yazısına dar geldiği için adı ve değeri yanında durur.

## FunnelChartOwnColors: Kendi renklerin
Aşamaların kendi renkleri: temanın bir rolü, aşamadan aşamaya açılarak. Her `PantrixFunnelStage` rengini kendi taşır; verilmeyen aşama sırasının grafik rengini alır.

## FunnelChartExported: Dışa aktarma
`export: PantrixChartExport(…)` grafiğin üstüne bir dışa aktarma düğmesi koyar: bas ve türü seç (PNG, SVG ya da PDF). Grafik dosyayı üretir ve `onExport`'a verir; altta adı ve boyu, PNG ise resmi görünür, "Dosyayı kaydet" onu sistemin kendi penceresiyle verir.

Dosyada aşamalar, değerleri ve oranları durur.
