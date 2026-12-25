Uygulamanın kendi kontrolü için erişilebilirlik yardımcıları: kütüphanenin bileşenlerinin kullandıkları.

- **Odak halkası.** `focusRing(_:shape:color:width:)` halkayı, görünüm odaktayken çevresine, halka kadar geniş bir boşluğun ötesine çizer; `inset: true` onu kenarın içine çizer, bittiği yerde kırpılan bir görünüm için. Görünümün odakta olup olmadığını bir `@FocusState` söyler. Bir modalın altında halka çizilmez: orada durana ulaşılamaz (`isUnderPantrixModal`).
- **Dokunma alanı.** `minTouchTarget(_:)` çizilene dokunmadan bir kontrole düzende en az o kadar yer verir ve onu bu yerin tamamında basılır kılar: 24 puntoluk bir ikon 44 puntoluk bir alanda basılır. Değeri temadan gelir, `theme.platform.minTouchTarget`; ferah yoğunluk onu büyütür.

## AccessibilityOwnControl: Kendi kontrolünün odağı ve dokunma alanı
Kendi kontrolünün odak halkası ve dokunma alanı. Yıldız 24 puntodur; `minTouchTarget` onu bir parmağa gereken 44 puntoda basılır kılar. Halkayı `focusRing` çizer, temanın `focusRing` renginde ve `theme.platform.focusRingWidth`'in söylediği kalınlıkta: 2 punto, iOS daha çok kontrasta ayarlıyken 3.

Bir klavye bağlıyken ve Tam Klavye Erişimi açıkken Tab ile yıldıza gel: halka görünür ve yanındaki satır bunu yazar. Parmakla basmak yıldıza odak vermez, halka da görünmez.
