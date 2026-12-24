İşaretli ya da boş bir kutu ve yanındaki etiket. Birbirinden bağımsız seçenekler içindir: bir bültene abone olmak, bir koşulu kabul etmek, bir listeden birkaç satırı seçmek. `PantrixTriStateCheckbox` üçüncü bir durumu da gösterir: altındaki satırların bir kısmı seçiliyken ne işaretli ne boş olan "tümünü seç" kutusu.

Kutu kendiliğinden bir şey değiştirmez: `checked` ne diyorsa odur. Basış, istenen değeri bağa yazar; durumu çağıran tutar.

- **Tek hedef.** Kutu, etiket ve yardım metni tek bir hedeftir: yazıya basmak da kutuyu değiştirir. Kutu ne kadar küçük olursa olsun satır, bir parmağa gereken 44 puntoyu tutar.
- **Etiket ve yardım metni.** `label` kutunun yanında, `supportingText` onun altında daha küçük bir yazıyla durur. Kutu, yazı kaç satır sürerse sürsün, etiketin ilk satırındadır.
- **Üç durum.** `PantrixTriStateCheckbox` bir `PantrixCheckboxState` alır: `.on`, `.off` ya da `.indeterminate`. Belirsiz kutu bir çizgi çizer ve VoiceOver onu kapalı diye değil, "Kısmen seçili" diye okur. Basışın neye yol açacağını çağıran söyler.
- **Hata.** `error` kutuyu ve yardım metnini temanın `danger` rolüne çevirir; VoiceOver'a girdinin geçersiz olduğu söylenir.
- **Form.** `field` alan `PantrixCheckbox` değerini, hatasını ve adını formun alanından alır. Kuralın mesajı ilk değişiklikten sonra ya da form gönderilmek istendiğinde görünür ve yardım metninin yerine geçer.
- **Salt okunur ve devre dışı.** `readOnly: true` verilen kutu basış ve odak almaz, adını ve durumunu yine söyler. `.disabled(true)` kutuyu devre dışı renklerle çizer.
- **Kendi renkleri.** `PantrixCheckboxColors` dolguyu, işareti ve kenarı ayrı ayrı alır; verilmeyen temanın rolünde kalır. Devre dışı ve hatalı kutu, renk verilse de temanın renkleriyle çizilir.
- **Stil.** `PantrixCheckboxStyle` kutunun boyunu, köşelerini ve çizgi kalınlığını, yanındaki sözcüklerin de yazısını değiştirir. Kutu 22 puntodur; köşeleri şekil ölçeğinin küçük adımıdır.
- **Kutu sonda.** `controlPosition: .end` kutuyu etiketin ardına, satıra verilen genişliğin sonuna koyar.
- **VoiceOver.** Satır tek bir öğe olarak duyulur: adı etiketidir, durumu temanın diliyle söylenir. Etiketi olmayan kutunun adını `accessibilityLabel` verir.
- **Hareket.** İşaret çizilerek gelir ve gider, dolgu onunla birlikte belirir ve solar. Hareketin azaltıldığı temada ikisi de bir anda olur.

## CheckboxLabelled: Etiket ve yardım metni
En yalın hâli: `checked` bağı durumu verir ve istenen değeri alır. `label` kutunun yanında, `supportingText` altında durur ve üçü tek bir hedeftir. Yazıya bas: kutu yine değişir.

## CheckboxSelectAll: Üç durum: tümünü seç
`PantrixTriStateCheckbox` üçüncü bir durumu çizer. Altındaki kutuların bir kısmı seçiliyken "Tüm bildirimler" ne işaretli ne boştur: bir çizgi gösterir ve VoiceOver "Kısmen seçili" der.

Durumu kutu değil, çağıran hesaplar: hepsi seçiliyse `.on`, hiçbiri seçili değilse `.off`, arada `.indeterminate`. Eylem yalnızca basıldığını bildirir; burada hepsini seçer, hepsi seçiliyken hepsini bırakır.

## CheckboxError: Hata
`error` kutuyu ve yardım metnini temanın `danger` rolüne çevirir ve VoiceOver'a girdinin geçersiz olduğu söylenir. Hata sürerken yardım metni mesajın kendisidir: neyin düzeltileceğini o söyler.

Burada hatayı örnek kendisi hesaplar: kutu boşken `error` true'dur. Kutuyu işaretle: renk ve metin eski hâline döner.

## CheckboxInAForm: Bir forma bağlı onay
`field` alan `PantrixCheckbox` bir formun alanına bağlıdır: değerini, hatasını ve adını alandan alır, `checked` verilmez. Alanın kimliği otomasyon anahtarıdır: bu kutu `Checkbox_terms`'tir.

Kutuyu işaretlemeden "Gönder"e bas: `.mustBeTrue` kuralının mesajı yardım metninin yerine geçer ve sayfa kutuyu görünür yere getirir. Kutu işaretlenince mesaj kalkar; form gönderilince uygulamanın snackbar'ı haber verir.

## CheckboxDisabledAndReadOnly: Devre dışı ve salt okunur
SwiftUI'ın kendi `.disabled(true)`'su kutuyu devre dışı renklerle çizer: kutu basış almaz ve VoiceOver onu soluk diye okur.

`readOnly: true` verilen kutu da basış ve odak almaz, ama renkleri değişmez, adını ve durumunu yine söyler. Yalnızca neyin seçildiğini göstermek içindir.

## CheckboxWithoutALabel: Etiketsiz: bir listenin satırında
Etiketi olmayan kutu: bir tablonun ya da bir listenin satırında yazı zaten satırın içindedir. Kutunun adını VoiceOver'a `accessibilityLabel` söyler: "1042 numaralı siparişi seç".

Satırdaki yazı kutunun parçası değildir: basılan yer kutu ve çevresinde parmak için ayrılan yerdir.

## CheckboxOwnColors: Kendi renkleri
`colors` yalnızca verilen alanları değiştirir: "Hediye paketi" kutusunun dolgusu uygulamanın kendi morundadır, işareti o morun üstünde okunan renktedir; kenarı temanın renginde kalır. Kutuyu boşalt: kenarı öteki kutularınkiyle aynıdır.

Bu renkler basılabilen ve hatasız bir kutunundur. İkinci kutuya da aynı renkler verildi, ama devre dışıdır: temanın devre dışı renkleriyle çizilir. Hatalı bir kutu da temanın `danger` rolünde kalır.

## CheckboxOwnStyle: Stil
`style` tek bir kutunun geometrisini değiştirir: `size` kutunun boyu, `shape` köşeleri, `strokeWidth` kenarın ve işaretin çizgi kalınlığıdır. Yalnızca verilen alanlar değişir; gerisi temanın stilinden gelir.

İlk kutu 24 puntodur ve çizgisi 3 punto; ikincinin köşeleri yuvarlatılmamıştır. Kutunun rengi stilin parçası değildir: o durumdan ve `colors`'tan gelir.

## CheckboxAtTheEnd: Kutu sonda
Kutu etiketin ardında (`controlPosition: .end`): bir listenin seçenekleri, kutular sütunun sonunda alt alta. Satırlar sütunun genişliğini kendiliğinden alır.
