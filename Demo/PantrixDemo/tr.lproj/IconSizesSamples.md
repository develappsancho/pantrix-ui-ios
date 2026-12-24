İkon boyutu ölçeği: ikonlar bu beş adımda çizilir, bir ekranın kendi çizdikleri de bileşenlerin kendileri de. Bileşenler ikonlarını stillerindeki bir adımla (`PantrixIconSizeSpec`) ister; tema ölçeği değiştirince hepsi onu izler.

- **Adımlar.** `xs` 12, `sm` 14, `md` 16, `lg` 20, `xl` 24 punto. `theme.iconSizes` en yakın temanın ölçeğidir; boyutu verilmeyen bir ikon `xl`'dedir.
- **Yoğunluk.** Yoğunluk ölçeği değiştirmez: ikon, yazı gibi, bir kontrolün söylediğinin parçasıdır; daha sıkı bir düzen isteyen daha küçük ikon istememiştir.
- **Adım ya da sabit.** Bir stilin ikonu bir adımdır (`.medium`) ya da ölçeğin dışında sabit bir boyuttur (`.fixed(28)`); `theme.iconSize(_:)` onu temanın ölçeğinde okur.
- **Kendi ölçeğin.** `PantrixTheme(iconSizes:)` adımların bir kısmını ya da hepsini değiştirir; verilmeyen adım varsayılanındadır. `PantrixIconSizes()` kütüphanenin kendi ölçeğidir.

## IconSizeSteps: Beş adım
Ölçeğin beş adımı, temanın verdiği gibi: her ikon bir adımın boyutundadır. Boyutu verilmeyen bir ikon en büyük adımdadır, `xl`.

## IconSizesOwnScale: Kendi ölçeğin
Aynı bileşenler iki ölçekle. Hiçbirine boyut verilmedi: ikon kendi stilinin adımında (`xl`), etiket `sm`'de, küçük ikon düğmesi `lg`'de çizilir. İlki kütüphanenin kendi ölçeğindedir (`PantrixIconSizes()`); ikincinin teması üç adımı büyütür, `PantrixIconSizes(sm: 16, lg: 24, xl: 28)`, ve bileşenler başka bir şey yapmadan büyür.

## IconSizesStepOrFixed: Adım ya da sabit
Bir stilin ikonu bir adımdır ya da sabit bir boyuttur. İlk etiketin stili ikonunu `md` adımında ister, ikincisi ölçeğin dışında 18 puntoda; ekranın kendi ikonu `theme.iconSize(.large)` ile temanın `lg`'sini okur. Stilin vermediği boyut `nil`'dir ve `??` onun yerine bir başkasını koyar.
