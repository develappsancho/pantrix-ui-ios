Süreler ve eğriler: bir geçişin ne kadar sürdüğü ve nasıl hızlanıp yavaşladığı. Kütüphanenin her animasyonu süresini buradan alır; uygulamanın kendi animasyonu da alırsa sistemin "Hareketi Azalt" ayarına kendiliğinden uyar.

- **Süreler.** `fast` 0,1, `normal` 0,2, `slow` 0,35 saniye. `theme.motion` en yakın temanınkidir.
- **Eğriler.** `standardEasing` çoğu geçişin, `emphasizedEasing` fark edilmesi istenen bir geçişin eğrisidir. `PantrixEasing` üç eğriyi taşır: `standard`, `emphasized`, `linear`; `curve` SwiftUI'ın `UnitCurve`'üdür.
- **Daha az hareket.** `reduceMotion` doğruyken `duration(_:)` sıfır verir: geçişler atlanır, bir spinner ya da bir iskelet durur. `motion` verilmeyen bir tema onu sistemden okur.

## MotionDurationsAndEasings: Süreler ve eğriler
Üç süre ve üç eğri. "Oynat"a bas: üstteki üç nokta aynı eğriyle `fast`, `normal` ve `slow` sürede, alttaki üçü aynı sürede üç eğriyle gider. Süre `duration(_:)` ile alınır: sistem hareketi azaltmışsa noktalar beklemeden yerine geçer.

## MotionReduced: Daha az hareket
Daha az hareket. Bir tema hareketini sistemden okur: "Hareketi Azalt" ayarı onun `reduceMotion`'ıdır. Anahtar aynı şeyi içteki bir temaya elle verir, `PantrixMotion(reduceMotion: true)`: spinner ve iskelet durur, süreler sıfırlanır.
