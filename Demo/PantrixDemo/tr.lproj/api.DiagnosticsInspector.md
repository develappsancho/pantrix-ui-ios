## PantrixDiagnosticsInspector

> Shows over an app what its theme's diagnostics have found: a button with the number of findings, and on its press a sheet that lists them, each with its check, where it was found and what puts it right.
Bir uygulamanın üstünde, temasının tanılamasının bulduğunu gösterir: bulguların sayısını taşıyan bir düğme ve basınca onları listeleyen bir sheet; her bulgu denetimiyle, bulunduğu yerle ve onu neyin düzelttiğiyle.

> A finding that is chosen in the list is outlined where it stands, until the screen is next pressed. While nothing has been found, nothing is shown. It is for development: leave it out of what people are given.
Listede seçilen bir bulgu, ekrana bir sonraki basışa kadar durduğu yerde çerçevelenir. Hiçbir şey bulunmamışken hiçbir şey gösterilmez. Geliştirme içindir: insanlara verilen sürümde bırakma.

### alignment

> Where the button stands over `content`.
Düğmenin `content`'in üstünde nerede durduğu.

### content

> The app's screen.
Uygulamanın ekranı.

### findings

> What the theme's diagnostics have found: the `diagnostics` of the theme around `content`.
Temanın tanılamasının bulduğu: `content`'in çevresindeki temanın `diagnostics`'i.

### tagKey

> The inspector's automation key: it is `DiagnosticsInspector_<tagKey>`, and its button's, its list's and its findings' tags are made from the key.
Inspector'ın otomasyon anahtarı: inspector `DiagnosticsInspector_<tagKey>` olur; düğmesinin, listesinin ve bulgularının etiketleri bu anahtardan yapılır.
