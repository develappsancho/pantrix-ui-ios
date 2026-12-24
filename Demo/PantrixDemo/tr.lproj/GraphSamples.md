Düğümler ve aralarındaki bağlar, kartlar olarak: bir belgenin yapısı, bir ekip, bir işin adımları. Kartların yerini grafik kendisi bulur; zemin sürüklenir ve yakınlaştırılır.

- **Yerleşim.** Hiçbir düğüme iki bağ gelmiyorsa grafik bir ağaçtır: her ebeveyn çocuklarının ortasında, her alt ağaç bir öncekine sınırlarının el verdiği kadar yakın. Gelen varsa katmanlara dizilir, bağların en az kesiştiği sırayla. Döngüyü kapatan bağ kesik çizgiyle, geriye çizilir ve tanılama onu bildirir.
- **Yön.** `.startToEnd` baştan sona gider (Arapçada sağdan sola), `.topToBottom` yukarıdan aşağı.
- **Kart.** Çerçeve grafiğin, içi uygulamanın: içinde `@Environment(\.pantrixGraphCard)` kartın seçili, odakta, açık olup olmadığını söyler. Boyutu verilen kart oluşturulmadan yerleşir ve yalnızca görünürken oluşturulur; verilmeyen içeriği kadar büyüktür, nerede durursa dursun oluşturulur ve ölçülür.
- **Seçim ve kapama.** Seçili kart ve açık kartlar uygulamanındır (`selectedKey`, `expanded`). `PantrixGraphFoldButton` kartı kapatır ve açar; `PantrixGraph.expandedToLevel(_:_:level:)` bir düzeye kadar açık olan kartları verir. Kartlar yeni yerlerine kayar; basılan kart ekranda yerinde kalır.
- **Gezinme.** Zemini sürükleme taşır, izleme dörtgeni ve tekerlek de; iki parmak, izleme dörtgeninde kıstırma ya da Control veya Command basılıyken tekerlek yakınlaştırır. `PantrixGraphState` yakınlaştırır, sığdırır ve bir kartı görünüme getirir; `PantrixGraphZoom` aynı düğmeleri ekranın kendi yerine koyar.
- **Klavye ve VoiceOver.** Klavye bağlıyken oklar grafiğin yönünde karttan karta gider, Return seçer, + ve − yakınlaştırır ve uzaklaştırır, 0 sığdırır. VoiceOver kartı adı, kardeşleri arasındaki yeri ve düzeyiyle, ağacın sırasıyla okur.
- **Otomasyon.** `tagKey` ile grafik `Graph_<tagKey>`, kartları `Graph_<tagKey>.Node_<anahtar>` olur.

## GraphDocument: Bir belgenin yapısı
Bir siparişin yapısı, her nesne ve dizi bir kart: başında adı ve sayısı, satırlarında tek satırlık değerleri. İçindeki nesne ve dizi kendi kartıdır, ona anahtarıyla ya da sırasıyla bağlıdır. Seçili kartın başı boyanır; düzey düğmeleri `expandedToLevel` ile açar, kartın oku kapatır.

## GraphTeam: Yukarıdan aşağı, kendi düğmeleriyle
Bir ekip yukarıdan aşağı, telefonun dar ekranındaki gibi; yakınlaştırma düğmeleri grafiğin köşesinde değil, ekranın kendi araç çubuğunda: `PantrixGraphState` yakınlaştırır, uzaklaştırır, %100'e getirir ve sığdırır.

## GraphPipeline: Katmanlar ve oklar
Bir sürümün adımları: kimi adıma iki adımdan bağ gelir, bu yüzden grafik katmanlara dizilir ve uçları oklu bağlarla; derlemeden imzaya giden bağ testlerin katmanından geçer. Bağın biçimi seçilir; yakınlaştırma düğmeleri grafiğin üstündeki `PantrixGraphZoom`'dadır. Döngüyü kapatan bir bağın nasıl çizildiği "Tanılama" sayfasındadır.

## GraphLarge: Binlerce kart
Bin beş yüz kart: yalnızca görünenler ve kenarlarındakiler oluşturulur, yerleşim ana iş parçacığının dışında hesaplanır. Grafik açılırken sığdırılır; düğme rastgele bir kartı seçer ve görünüme getirir.

Bu grafik kayan bir sayfanın içinde: `panning: .twoFingers` ile üstüne düşen tek parmak sayfayı kaydırır, grafiği iki parmak taşır. İzleme dörtgeni, tekerlek ve klavye onu yine tek başına taşır.

## GraphOwnLook: Kendi renkleri ve ölçülen kartlar
Kendi renkleri, düz zemini ve dik açılı bağlarıyla bir grafik; kartlarının boyutu verilmemiştir, her biri içeriği kadar ölçülür. Kart kendi kapatma düğmesini `toggle()` ile kurar: kapalıyken kaç çocuğu olduğunu yazar, klavye üstündeyken kenarına bir işaret koyar.
