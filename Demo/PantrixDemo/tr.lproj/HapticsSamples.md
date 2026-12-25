Dokunsal geri bildirim: bir bileşen titreşim deseni değil, ne söylediğini ister: bir seçim, açılan ya da kapanan bir anahtar, bir başarı, bir hata. Cihaz o anlam için iOS'un kendi desenini çalar.

- **Anlamlar.** `PantrixHapticType` söylenenin adıdır: `selection`, `toggleOn`, `toggleOff`, `success`, `warning`, `error`, `impact`, `longPress`.
- **Sistemin desenleri.** `PantrixSystemHaptics.system` cihazın kendisidir ve başkası verilmeyen bir temanın çaldığıdır. iOS'un bir anahtar için kendi deseni yoktur: açılmak da kapanmak da bir seçim gibi duyulur. `PantrixNoHaptics` bir şey çalmaz.
- **Temanın.** `PantrixTheme(haptics:)` bileşenlerin dokunsallarını başka bir yere verir: `.noOp` ile bir ayardan kapatmak ya da bir testte saymak için. `theme.haptics` en yakın temanınkidir.

## HapticsOfComponents: Bileşenlerin dokunsalları
Bileşenlerin istediği dokunsallar. İçteki tema cihazın desenlerini çalan ama önce adını tutan bir `PantrixHaptics` alır: anahtarı ve onay kutusunu değiştir, alttaki satır bileşenin ne istediğini söyler. Simülatörde satır yazılır ama bir şey titremez.

## HapticsOfTheApp: Uygulamanın kendi dokunsalı
Uygulamanın kendi dokunsalı: bir iş bittiğinde ya da bir hata olduğunda uygulama da aynı yerden ister, `theme.haptics.perform(_:)`. iPhone'da her düğme kendi anlamının desenini çalar.
