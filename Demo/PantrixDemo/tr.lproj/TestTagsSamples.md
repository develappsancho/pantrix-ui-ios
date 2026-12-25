Otomasyonun bir bileşeni bulduğu etiket: `Bölüm.Bileşen_anahtar`. Etiket görünen yazıdan değil, dilden bağımsız bir anahtardan gelir: uygulama başka bir dilde açılınca testler kırılmaz. iOS'ta bileşenin erişilebilirlik tanımlayıcısıdır.

- **Anahtar.** Bir bileşenin `tagKey`'i, forma bağlı bir bileşende alanın `id`'si: `"pay"` verilen `PantrixButton(_:tagKey:action:)` `Button_pay` olur. Anahtar verilmeyen bir bileşenin etiketi yoktur.
- **Bölüm.** `PantrixTestScope("Checkout") { … }` içindeki etiketlerin başına bölümün adını koyar; iç içe bölümler birleşir: `Checkout.Payment.Button_pay`. `@Environment(\.pantrixTestScope)` o noktadaki bölümdür.
- **Politika.** `PantrixTestTagPolicy.stable` etiketler, `.off` hiçbir şeyi etiketlemez; onu `PantrixTheme(testTagPolicy:)` verir, `theme.testTagPolicy` okur.
- **Kendi bileşenin.** `pantrixTestTagOf(_:tagKey:scope:)` aynı kuralla bir etiket kurar, `pantrixTestTag(_:)` onu bir görünüme koyar. Bir bileşenin üstüne kurulan kontrolün anahtarı `derivedTagKey(_:part:)`'tır.
- **Testin aradığı.** Aynı `pantrixTestTagOf(_:tagKey:scope:)` bir bileşenin bir anahtarla ve bir bölümde taşıdığı etiketi ekran kurulmadan verir: bir arayüz testi ya da bir Maestro akışı bu etiketi arar.

## TestTagsInAScope: Bir bölümdeki düğme
Bir düğmenin etiketi iki bölümün içinde. Düğmeye yalnızca `tagKey: "pay"` verildi; bölümler (`PantrixTestScope`) etiketin başına adlarını koyar. Alttaki satır aynı etiketi, ortamdan okuduğu bölümden (`\.pantrixTestScope`) `pantrixTestTagOf` ile kurar ve politikayı `theme.testTagPolicy`'den okur.

## TestTagsOwnComponent: Kendi bileşeninin etiketi
Uygulamanın kendi bileşeni de aynı kuralla etiketlenir: `PriceRow` etiketini `pantrixTestTagOf` ile kurar ve `pantrixTestTag` ile kendine koyar. İçindeki düğme satırın üstüne kurulmuştur: anahtarı `derivedTagKey("total", part: "edit")`'tir, `total_edit`. Alttaki satır etiketleri yazar.

Satır, içindekilerin kabıdır (`accessibilityElement(children: .contain)`): o olmadan iOS satırın tanımlayıcısını satırdaki her şeye verir.

## TestTagsOff: Etiketsiz bir yayın
Etiketsiz bir yayın: `testTagPolicy: .off` verilen tema ağaca hiçbir etiket koymaz. Bileşen etiketini yine bilir ve olayları onunla gider: `pantrixTestTagOf` etiketi kurar, `pantrixTestTag` onu ağaca koymaz. Uygulamanın kendisinin koyduğu bir `accessibilityIdentifier` yine durur: bir dış aracın beklediği birkaç etiket için.

## TestTagsLookedFor: Testin aradığı etiket
Bir testin aradığı etiket, ekran kurulmadan: `pantrixTestTagOf("Button", tagKey: "Save draft", scope: "Editor")`. Anahtar etikete küçük harflerle ve a'dan z'ye bir harf ya da bir rakam olmayanların yerine `_` ile girer, 32'sinden sonrası kesilir: `Editor.Button_save_draft`. Düğmenin ekranda taşıdığı etiket de odur.
