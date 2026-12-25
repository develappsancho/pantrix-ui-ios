Kütüphanenin bileşenlerinin kurulduğu yapı taşları: kendi katmanını, kendi ipucunu ya da kendi kontrolünü yazan bir uygulama da onları kullanır.

- **Modal katman.** `PantrixModalLayer { … }` içindekinin, kapanana kadar tuşları ve basışları alan bir katman olduğunu söyler: altındaki odak halkaları gizlenir ve orada duran bunu `isUnderPantrixModal` olarak okur. Katmanın kendisini uygulama gösterir, örneğin `fullScreenCover` ile. `pantrixModal` ise kütüphanenin gösterdiği bir katmandır ve bunu kendiliğinden söyler.
- **Kendiliğinden çıkan.** `pantrixTransient(_:onDismiss:)` bir şeyin kimse açmadan çıktığını söyler, bir ipucu gibi. Bir anda biri vardır: pencerede bir başkası, bir tooltip de olsa, çıkınca bu kalkar; Escape de onu, odak nerede olursa olsun kaldırır.
- **Basış göstergesi.** `PantrixPressIndication` uygulamanın kendi düğmelerinin düğme stilidir: basılırken basılanı hafif bir örtü kaplar, açık temada siyah, koyu temada beyaz. `pressColor` başka bir renk, `pressAlpha` örtünün ne kadar güçlü olduğunu, `shape` basılanın dış çizgisini verir.

## BuildingBlocksOwnLayer: Kendi katmanın
Kendi katmanın: düğme pencerenin ortasında uygulamanın kendi kartını açar, SwiftUI'ın zemini saydam bir `fullScreenCover`'ında. İçi bir modal katmandır (`PantrixModalLayer`): açıkken altındaki sayfanın odak halkaları görünmez ve düğmenin altındaki satır sayfanın bir modalın altında olduğunu (`isUnderPantrixModal`) yazar. Katmanın kendi içi onun altında değildir. Escape, VoiceOver'ın kaçış hareketi ve kartın dışına basmak onu kapatır, her biri uygulamanın kendi koduyla.

Örtü sayfanın ortamını yanına alır: tema, dil ve etiketlerin bölümü onda da aynıdır ve bir Maestro akışı "Kapat" düğmesini `Button_close_layer` diye bulur.

## BuildingBlocksTransient: Kendiliğinden çıkan bir ipucu
Kendiliğinden çıkan bir ipucu. "İpucunu göster" bir ipucu çıkarır ve `pantrixTransient` onun çıktığını pencereye söyler: bir klavye bağlıyken Escape'e bas, odak nerede olursa olsun ipucu kalkar. Sayfada çıkan bir tooltip de onu kaldırır: bir pencere bunlardan bir anda birini gösterir.

## BuildingBlocksPressAndModifier: Basış göstergeleri ve koşula bağlı bir kenar
Basış göstergeleri ve koşula bağlı bir kenar. Üç kare üç göstergeyle basılır: temanın kendisininki (`PantrixPressIndication()`), markanın renginde biri (`pressColor`) ve daha güçlü, kırmızı bir tane (`pressAlpha: 0.3`). Bir kareye bas: seçilir ve kenarı kalınlaşır. Kenar, kalınlığı ve rengi bir koşula bağlı tek bir değiştiricidir; hiçbiri eklenip çıkarılmaz.
