Açık ya da kapalı olan ve hemen uygulanan bir ayar: bir iz, üstünde kayan bir başparmak ve yanındaki etiket. Bildirimler, Wi-Fi, pil tasarrufu gibi. Yanlış olabilen bir cevap için onay kutusu kullanılır: anahtar bir ayardır.

Anahtar kendiliğinden bir şey değiştirmez: `checked` ne diyorsa odur. Basış ve sürükleme, istenen değeri bağa yazar; durumu çağıran tutar.

- **Tek hedef.** İz, etiket ve yardım metni tek bir hedeftir: yazıya basmak da anahtarı çevirir. İz ne kadar küçük olursa olsun satır, bir parmağa gereken 44 puntoyu tutar.
- **Sürüklenen başparmak.** Başparmak izin ortasını geçip bırakılırsa anahtar açılır, geçmeden bırakılırsa kapanır; başladığı yanda bırakılırsa yerine kayar ve hiçbir şey yazılmaz. Sürükleme okuma yönüyle gider: sağdan sola düzende açık uç soldadır.
- **iOS'un çizdiği gibi.** Başparmak her durumda tek boydadır ve her zaman beyazdır, altında bir gölge vardır ve izin kenarı yoktur. `PantrixSwitchStyle`'ın her durum için bir boyu vardır: başparmağı açılırken ve tutulurken büyüyen bir tasarım için.
- **VoiceOver.** Satır tek bir anahtar olarak duyulur: adı etiketidir, açık mı kapalı mı olduğu temanın diliyle söylenir. Etiketi olmayan anahtarın adını `accessibilityLabel` verir.
- **Hata.** `error` yalnızca yardım metnini temanın `danger` rolüne çevirir ve VoiceOver'a söylenir. Anahtarın kendisi renklerini korur.
- **Form.** `field` alan `PantrixSwitchButton` değerini, hatasını ve adını formun alanından alır. Kuralın mesajı ilk değişiklikten sonra ya da form gönderilmek istendiğinde görünür ve yardım metninin yerine geçer.
- **Salt okunur ve devre dışı.** `readOnly: true` verilen anahtar basış, sürükleme ve odak almaz, adını ve durumunu yine söyler. `.disabled(true)` anahtarı devre dışı renklerle çizer.
- **Kendi renkleri.** `PantrixSwitchColors` açık ve kapalı izin, açık ve kapalı başparmağın ve kenarın rengini ayrı ayrı alır; verilmeyen temanınki kalır. Devre dışı anahtar, renk verilse de temanın renkleriyle çizilir.
- **Stil.** `PantrixSwitchStyle` izin enini ve boyunu, başparmağın kapalı, açık ve basılı hâldeki boyunu, kenarın kalınlığını ve başparmağın gölgesini verir. Etiketin yazısını `labelStyle` verir; iz o yazının ilk satırında durur.
- **Anahtar sonda.** `controlPosition: .end` izi etiketin ardına koyar, bir ayarlar ekranındaki gibi: iz satıra verilen genişliğin sonunda durur ve etiket kalan yerde sarar.
- **Hareket.** Başparmak kayar ve iz onunla birlikte `primary` rengine döner. Hareketin azaltıldığı temada ikisi de bir anda olur.

## SwitchButtonLabelled: Etiket ve yardım metni
En yalın hâli: `checked` bağı durumu verir ve istenen değeri alır. İz, etiket ve yardım metni tek bir hedeftir: yazıya basmak da anahtarı çevirir.

Başparmağı sürükle: izin ortasını geçip bırakılırsa anahtar döner. Ortayı geçmeden bırakılırsa yerine kayar ve bağa hiçbir şey yazılmaz.

## SwitchButtonWithoutALabel: Etiketsiz: uygulamanın kendi satırında
Sözcükleri başta, anahtarı sonda olan bir satır uygulamanın kendi satırı olabilir: yazı ayrı bir `PantrixText`'tir, anahtar etiketsizdir. Anahtarın adını VoiceOver'a `accessibilityLabel` söyler.

Bu düzende yazı hedefin parçası değildir: basılan yer anahtar ve çevresinde parmak için ayrılan yerdir.

## SwitchButtonError: Hata
`error` yardım metnini temanın `danger` rolüne çevirir ve VoiceOver'a girdinin geçersiz olduğu söylenir. Anahtarın kendisi renklerini korur: anahtar bir ayardır, yanlış olabilen bir cevap onay kutusunun işidir.

Burada hatayı örnek kendisi hesaplar: anahtar kapalıyken `error` true'dur. Anahtarı aç: metin eski rengine döner.

## SwitchButtonInAForm: Bir forma bağlı ayar
`field` alan `PantrixSwitchButton` bir formun alanına bağlıdır: değerini, hatasını ve adını alandan alır, `checked` verilmez. Alanın kimliği otomasyon anahtarıdır: test etiketi `SwitchButton_two_step` olur.

İki adımlı giriş kapalıyken "Kaydet"e bas: `.mustBeTrue` kuralının mesajı yardım metninin yerine geçer ve sayfa anahtarı görünür yere getirir. Anahtarı açıp yeniden dene: uygulamanın snackbar'ı ayarların kaydedildiğini söyler.

## SwitchButtonDisabledAndReadOnly: Devre dışı ve salt okunur
SwiftUI'ın kendi `.disabled(true)`'su anahtarı devre dışı renklerle çizer: basış ve sürükleme almaz, VoiceOver onu soluk diye okur. Açık mı kapalı mı olduğunu başparmağın yeri yine gösterir.

`readOnly: true` verilen anahtar da basış, sürükleme ve odak almaz, ama renkleri değişmez, adını ve durumunu yine söyler.

## SwitchButtonOwnColors: Kendi renkleri
`colors` yalnızca verilen alanları değiştirir: burada açık izin ve açık başparmağın rengi verildi. Anahtarı kapat: iz ve başparmak temanın renklerindedir. Arada, başparmak kaydıkça iz ve başparmak bir renkten ötekine döner.

Uygulamanın moru temanın hiçbir rolünde yok; böyle bir izin üstündeki başparmağın rengini de çağıran verir. Devre dışı bir anahtar, renk verilse de temanın renkleriyle çizilir.

## SwitchButtonOwnStyle: Stil
`style` tek bir anahtarın geometrisini değiştirir. Yalnızca verilen alanlar değişir; gerisi temanın stilinden gelir.

İlk anahtara üç alan verildi: başparmak hep beyazdır (`thumbAlwaysLight`), altında bir gölge vardır (`thumbShadow`) ve kapalı izin kenarı yoktur (`strokeWidth: 0`). Bunlar kütüphanenin de değerleridir; anahtarlarını başka türlü çizen bir tema için verilir. İkincisi daha büyük bir izdir: izin eni ve boyu ile başparmağın üç hâldeki boyu birlikte verildi. Etiketi de `labelStyle` ile temanın `callout`'uyla, kalın yazıldı; iz o yazının ilk satırında durur.

## SwitchButtonAtTheEnd: Anahtar sonda
Bir ayarlar ekranı: iz etiketin ardında (`controlPosition: .end`). Satırlar sütunun genişliğini kendiliğinden alır, izler alt alta, sütunun sonunda durur; uzun bir etiket kalan yerde sarar.
