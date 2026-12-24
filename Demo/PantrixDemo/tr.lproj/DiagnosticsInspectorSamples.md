Temanın tanılamasının bulduğu, uygulamanın üstünde: bulguların sayısını gösteren bir düğme, basınca bir liste; listeden seçilen bulgunun bileşeni ekranda çerçevelenir. Bu uygulamanın kendisi de onun altındadır: pencerenin alt köşesinde bir düğme varsa, o uygulamanın kendi bulgularınındır. Geliştirme içindir: insanlara verilen sürümde bırakılmaz.

- **Uygulamayı sarar.** `PantrixDiagnosticsInspector(findings: findings) { App() }`: içerik yeri doldurur ve düğmeye gelenler dışında her basışı alır.
- **Bulgu yokken görünmez.** Düğme ilk bulguyla gelir, liste temizlenince gider.
- **Çerçeve.** Listeden seçilen bulgunun bileşeni, ekrana bir sonraki basışa kadar çerçevelenir; bileşeni ekranda olmayan bir bulgu bunu söyler ve seçilemez.
- **Yeri.** `alignment` düğmenin köşesini seçer; varsayılan bitiş kenarının altıdır (`.bottomTrailing`).

## DiagnosticsInspectorOverAScreen: Bir ekranın üstünde
Bir ekran, iki bulgusuyla: soluk renkli bir düğme ve adı boş bir ikon düğmesi. Ekran geldikten biraz sonra bulunurlar. Bitiş kenarının altındaki düğmeye bas, listeden bir bulgu seç: bileşeni çerçevelenir.

## DiagnosticsInspectorAtTheTop: Düğmesi üstte
Düğme üstte, bir bar'ın eylemlerinin yanında durabileceği yerde.
