Tek renkle çizilen, kare bir ikon. Rengini çoğunlukla kendisi bulur: durduğu yerin içerik rengini alır, bir düğmenin içinde düğmenin etiketiyle aynı renkte çizilir.

İkon bir resim değildir: kaynağının kendi renkleri kullanılmaz, hepsi tek renge boyanır. Kendi renkleriyle çizilecek bir fotoğraf, bir çizim ya da bir logo `PantrixImage`'dır.

- **Üç kaynak.** Kütüphanenin bir ikonu, `.check`; uygulamanın kendi ikonu, bir SVG'nin yollarından kurulan bir `PantrixVector`; ya da herhangi bir `Image`: Apple'ın sembollerinden biri ya da uygulamanın kaynaklarındaki bir şekil. Hepsi aynı boyutta ve tek renkle çizilir.
- **Boyut.** `size` ikonun genişliği ve yüksekliğidir; verilmezse temanın `PantrixIconStyle`'ındaki boyut, ikon boyutu ölçeğinin `xl`'i, Pantrix'in kendi ölçeğinde 24 punto. Kaynağın kendi boyutu ne olursa olsun ikon bu boyutta çizilir.
- **Renk.** `tint` verilmeyen ikon durduğu yerin içerik rengini alır: bir düğmenin etiketinin rengini, devre dışı bir kontrolün soluk rengini. Hiçbir şeyin renk vermediği yerde temanın `onSurface` rengiyle çizilir.
- **VoiceOver.** `accessibilityLabel` verilen ikonu VoiceOver o sözle okur. Verilmeyen ikon süstür ve VoiceOver'dan gizlenir: yanındaki etiketin ne olduğunu zaten söylediği ikon içindir.
- **Kütüphanenin ikonları.** `PantrixVector` bileşenlerin kendi ikonlarını ve bir uygulamanın ekranları için birkaçını taşır: 24 birimlik ızgarada, 2 birim kalınlığında, uçları ve köşeleri yuvarlak çizgiler.
- **Sağdan sola.** Geriyi ve ileriyi gösteren altı ikon sağdan sola düzende aynalanır: `chevronBack`, `chevronForward`, `firstPage`, `lastPage`, `arrowBack` ve `arrowForward`. Ötekiler her dilde aynı çizilir.
- **Otomasyon.** `tagKey` verilen ikon `Icon_<tagKey>` etiketini taşır. Anahtar verilmeyen ikon etiketlenmez.

## IconDecorativeAndNamed: Süs olan ve adı olan ikon
En az yazılan hâli: yalnızca ikon, `PantrixIcon(.check)`. `accessibilityLabel` verilmeyen ikon süstür.

İlk satırda ikonun yanında ne olduğunu söyleyen bir etiket var. İkon VoiceOver'dan gizlenir, o da yalnızca "Kaydedildi" der. İkinci satırdaki ikon tek başına durur ve anlamı kendisi taşır: `accessibilityLabel`'ı "Uyarı"dır, VoiceOver onu okur. Bu söz ikonun neye benzediğini değil, ne dediğini söyler.

## IconSizes: Boyutlar
`size` ikonun genişliği ve yüksekliğidir: 16, 20, 24, 32 ve 48 punto. Ortadaki ikona boyut verilmedi: temanın ikon stilindeki boyuttadır, 24 punto.

İkon, kaynağının kendi boyutu ne olursa olsun bu boyutta çizilir. Çizgisi ızgarasına göredir, 24 birimde 2 birim: ikonla birlikte kalınlaşır ve incelir.

## IconTintAndContentColour: Renk ve durduğu yerin rengi
İlk satır: renk verilmeyen ikon sayfada temanın `onSurface` rengiyle çizilir; `tint` ona bir rolün rengini verir.

İkinci satırdaki ikonların hiçbirine `tint` verilmedi. Her biri durduğu yerin içerik rengini aldı: `primary` ile doldurulmuş bir yüzeyde o dolgunun üstünde okunan rengi, bir düğmenin içinde etiketin rengini, devre dışı bir düğmede onun soluk rengini.

## IconSources: Üç kaynak: kütüphaneninki, kendi ikonun, bir görsel
Üç kaynak, aynı boyutta ve aynı renkte. İlk ikon kütüphanenindir. İkincisi uygulamanın kendisinin: `PantrixVector`, bir SVG'nin yollarının `d`'sinde duranı alır, 24 birimlik bir ızgarada. `lines` kütüphanenin ikonları gibi iki birim kalınlığında çizilir, `fills` doldurulur; geriyi ya da ileriyi gösterene `isMirrored: true` verilir.

Üçüncüsü ve dördüncüsü birer `Image`: Apple'ın sembollerinden biri ve uygulamanın bir resmi. `PantrixIcon` bir `Image`'ı tek renge boyar ve kendi boyutuna getirir; bir bitmap `Image(uiImage:)` ile verilir. Manzara kenardan kenara boyalıdır, ondan geriye yalnızca bir kutu kalır: ikon, saydam zeminde bir şekilden yapılır. Sonuncusu aynı manzaranın `PantrixImage` ile çizilmiş hâlidir: resim kendi renklerini korur.

## IconRightToLeft: Sağdan sola aynalanan ikonlar
Geriyi ve ileriyi gösteren ikonlar okuma yönünü izler: sağdan sola bir düzende aynalanırlar. Arama merceği ve oynatma üçgeni aynalanmaz: her dilde aynı çizilirler.

İki satırda da aynı altı ikon aynı sırayla yazıldı. İkinci satır sağdan sola düzendedir: ikonlar sağdan sola dizilir ve oklar ters yöne bakar; arama ve oynatma ikonları ise olduğu gibi çizilir.

## IconGallery: Bütün ikonlar
`PantrixVector.all`, kütüphanenin bütün ikonları, adlarıyla. Ad kodda yazıldığı gibidir: `PantrixIcon(.check)`. Adı `Filled` ile bitenler bir gezinme bar'ında bulunulan hedef içindir. Altında "aynalanır" yazanlar sağdan sola düzende ters çevrilir; bu bilgi ikonun kendisinden, `isMirrored`'dan okunur.

Adları altlarında yazdığı için ikonlar süstür ve VoiceOver'dan gizlidir.

## IconStyleOverride: Stille varsayılan boyut
Boyut verilmeyen ikonun boyutu stilindedir: `PantrixIconStyle`. `pantrixStyles(_:)` onu ekranın bir bölümü için değiştirir, `PantrixTheme`'in `styles` parametresi uygulamanın tamamı için. Burada ilk ikon boyutunu stilden alır, ikincisine `size` verildi: parametre stilin üstündedir.
