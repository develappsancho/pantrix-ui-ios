Bileşenlerin iOS'ta uyduğu kurallar ve sistemin erişilebilirlik ayarları. Tema bunları kendisi okur ve bileşenlere söyler; uygulama da aynı yerden okuyabilir.

- **Sistemin kuralları.** `PantrixPlatform` erişilebilirlik kararlarıdır: en küçük dokunma alanı, odak halkasının kalınlığı ve yalnızca klavye için mi olduğu. `PantrixPlatform.of(highContrast:)` iOS'unkini verir: 44 punto ve 2 punto kalınlığında bir halka, sistem daha çok karşıtlık isterken 3. `theme.platform` en yakın temanınkidir; `PantrixTheme(platform:)` içindekilere başkasını verir.
- **Sistem ayarları.** Hareketi azaltmak, yüksek karşıtlık, renkten başka işaretlerle ayırmak ve sistemin dili SwiftUI'ın ortamındadır; `PantrixLocale` sonuncusundan bileşenlerin dilini yapar. Cihazın saatinin UTC'den farkı `PantrixClock.systemUTCOffset`'tir.
- **İmlecin altında.** SwiftUI iOS'ta bir uygulamaya imleç şekli vermez. Sürüklenince bir şeyi büyüten ya da küçülten bir denetim, izleme dörtgeninin ya da farenin imlecine SwiftUI'ın `hoverEffect(_:)`'iyle karşılık verir.

## PlatformThisDevice: Bu cihaz
Bu cihaz: işletim sistemi ve bileşenlerin onda uyduğu kurallar (`PantrixPlatform.of(highContrast:)`). Temanın söylediği dokunma alanı (`theme.platform`) başka olabilir: bu uygulamanın "Ayarlar"ından bir yoğunluk seçilir ve ferah olanı onu büyütür; cihazınki değişmez.

## PlatformSystemSettings: Sistem ayarları
Sistemin ayarları, okundukları anda: hareketi azaltmak, karşıtlığı artırmak, renkten başka işaretlerle ayırmak (iOS'ta "Renksiz Ayırt Et"), sistemin dili ve saatinin UTC'den farkı. Saatin farkından başka hepsi SwiftUI'ın ortamındaki değerlerdir: ayar değişince satırlar da değişir.

## PlatformOtherRules: Başka kurallar
Ekranın bir bölümü için başka kurallar: içteki temaya `PantrixPlatform(minTouchTarget:)` verildi, eldivenle basılan bir ekranın isteyeceği gibi. Bileşenler eskisi kadar büyük çizilir; büyüyen, parmağın onlara bastığı yerdir: 44 puntodan 64'e. "Daha büyük"ü seç ve anahtarla düğmenin çevresindeki boşluğa bak. Metin alanı olduğu gibi kalır: 44 puntosu stilinindir.

## PlatformResizePointer: İmlecin altında bir tutamaç
Bir paneli kenarından sürükleyerek genişletmek, alt kenarından sürükleyerek uzatmak. Şeridin işareti ince olsa da kendisi bir parmağa gereken kadar geniştir, `theme.platform.minTouchTarget` kadar. iPad'de şerit, izleme dörtgeninin ya da farenin imlecine `hoverEffect(.automatic)` ile karşılık verir; parmağın altında imleç yoktur. Sürükleyince neyin değişeceğini söyleyen şekiller, SwiftUI'ın `pointerStyle(_:)`'ı, iOS'ta yoktur.

VoiceOver her şeridi artırılıp azaltılan bir değer olarak duyar. Gerçek bir tutamaç klavyeye de açık olmalıdır: `PantrixListDetailScaffold(resizable: true)`'nun tutamacı öyledir.
