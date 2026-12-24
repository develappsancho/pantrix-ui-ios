Yan yana duran birkaç seçenek tek bir kontrolde, biri seçili. Tek bir kontrol olarak çizilmiş bir radyo grubudur ve seçim, çevresindeki ekranı hemen değiştirir: bir listenin sırasını, bir grafiğin aralığını, bir haritanın katmanını.

Bir iki sözcüklük, iki ila beş seçenek içindir. Daha çok ya da daha uzun seçenek için radyo grubu, bir seçim değil de işler için düğmeler kullanılır. Kontrol kendiliğinden bir şey seçmez: `selected` bağında hangi değer varsa o seçilidir; basış ve ok tuşları istenen değeri oraya yazar.

- **Kayan hap.** Seçili segmentin altındaki hap oraya kayar ve etiketi `primary` renginde yazılır. Seçili segmente yeniden basmak bir şey yapmaz.
- **Genişlik.** `fullWidth` (varsayılan) kontrolü verilen genişliğe yayar ve segmentlere eşit pay verir: etiketler başka bir dilde ne derse desin segmentler yerinde kalır. `fullWidth: false` her segmenti etiketi kadar yapar.
- **İkonlar.** `PantrixSegmentOption(icon:)` etiketin önüne, etiketin renginde bir ikon koyar; VoiceOver onu atlar.
- **Yuvalar.** `leading` ikonun yerine, `trailing` etiketin arkasına uygulamanın kendi parçasını koyar: bir sayı, renkli bir nokta. İkisi de etiketin rengini ve yazısını alır; VoiceOver içlerinde yazanı etiketle birlikte okur.
- **Seçilemeyen segment.** `PantrixSegmentOption(enabled: false)` tek bir segmenti kapatır: basılmaz ve ok tuşları onu atlar. Kontrole verilen `.disabled(true)` hepsini kapatır; hap yerinde kalır ve seçim okunmaya devam eder.
- **Hiçbiri seçili değilken.** `selected` hiçbir seçeneğin değeri değilse, nil de öyledir, hiçbir segment seçili değildir ve hap çizilmez.
- **Klavye.** Tam Klavye Erişimi'nde, odak bir segmentteyken ok tuşları sonraki ya da önceki segmenti seçer, sondan başa döner ve seçilemeyeni atlar; sağdan sola düzende yönler değişir.
- **VoiceOver.** Bir düğmeler grubu okunur: her segment etiketiyle adlandırılır, biri seçilidir. Grubun adını `accessibilityLabel` verir.
- **Kendi renkleri ve stil.** `PantrixSegmentButtonColors` izin, hapın ve seçili ile seçili olmayan etiketlerin rengini, `PantrixSegmentButtonStyle` izin şeklini, yüksekliğini ve iç boşluklarını verir. `labelStyle` etiketlerin yazısını değiştirir; renkleri segmentin durumundan gelir.
- **Boyut.** İz 32 punto yüksekliğinde, orta yuvarlak köşeli bir dikdörtgendir ve çevresinde bir parmağın istediği 44 punto kadar yer ayrılır. Dynamic Type yazıyı büyütünce izden uzun olan etiket izi de uzatır.

## SegmentButtonFullWidth: Genişliği eşit paylaşan segmentler
En yalın hâli: seçenekler ve seçili değerin bağı. Kontrol verilen genişliğe yayılır ve üç segment onu eşit paylaşır (`fullWidth`, varsayılan). Seçim hemen uygulanır: altındaki satır seçilenle birlikte değişir.

Seçili segmentin altındaki hap oraya kayar ve etiketi `primary` renginde yazılır. Tam Klavye Erişimi'nde ok tuşları seçimi bir sonrakine ya da bir öncekine taşır.

## SegmentButtonAsWideAsItsLabels: Etiketleri kadar geniş
`fullWidth: false` her segmenti etiketi kadar geniş yapar: bir araç çubuğunda ya da bir başlığın yanında kontrol yalnızca gerektiği kadar yer tutar. Yer hepsine yetmezse kısa etiketler bütün kalır, uzun olanlar kalanı paylaşır.

İki kontrol de böyledir: dört seçenekli bir zaman aralığı ve üç seçenekli bir platform seçimi.

## SegmentButtonIcons: İkonlar ve seçilemeyen bir segment
`PantrixSegmentOption(icon:)` etiketin önüne bir ikon koyar: ikon etiketin rengindedir ve VoiceOver onu atlar.

"Klasörler" henüz açık değil (`enabled: false`): devre dışı renkle yazılır, basılmaz ve ok tuşları onu atlar.

`accessibilityLabel` grubun adıdır: VoiceOver segmentlerden önce "Görünüm" der, hangi seçimin yapıldığını.

## SegmentButtonSlots: Sayılar ve renkli noktalar
Seçeneğin iki yuvası etiketin iki yanına uygulamanın kendi parçasını koyar: `leading` önüne, ikonun yerine ve bir ikondan büyük olmadan; `trailing` arkasına. İkisine de segmentin durumundaki etiket rengi ve yazısı verilir: buradaki sayılar seçili segmentte ana renkte, ötekilerde sessiz renktedir. Bir yuva kendi rengini seçebilir: her durum grubunun noktası kendi rengindedir.

VoiceOver sayıyı etiketten sonra okur: "4xx, 30". Sayılarıyla dört etiket bir iPhone'un kartına ancak sığar: `PantrixSegmentButtonStyle(segmentPadding:)` iki yanlarında temanın bıraktığından az yer bırakır.

## SegmentButtonNothingSelected: Hiçbiri seçili değilken
`selected` hiçbir seçeneğin değeri değilse hiçbir segment seçili değildir ve hap çizilmez; nil de böyle bir değerdir. Bir cevabın önceden seçilmemesi gereken yerde kullanılır.

Birine bas: hap orada belirir. Bundan sonra seçim iki segment arasında kayar; kontrol seçimi kendiliğinden kaldırmaz.

## SegmentButtonOwnColors: Kendi renkleri
`colors` yalnızca verilen alanları değiştirir: burada hap uygulamanın kendi morundadır (`pill`), üstündeki etiket o morun üstünde okunan renktedir (`selectedContent`); iz ve seçili olmayan etiketler temanın renginde kalır.

Uygulamanın moru temanın hiçbir rolünde yok: böyle bir hapın üstünde okunan rengi de çağıran verir. Devre dışı bir kontrolün izi ve seçilemeyen bir segment, renk verilse de temanın renkleriyle çizilir.

## SegmentButtonDisabled: Devre dışı
`.disabled(true)` her segmenti kapatır: iz ve etiketler devre dışı renklerle çizilir, kontrol basış ve odak almaz. Hap yerinde kalır: hangi seçeneğin seçili olduğu yine okunur.

Bu kontrolün seçenekleri ilk örnektekilerle aynıdır. Segmentler kontrolün test etiketi içinde adlandırıldığı için çakışmazlar: oradaki `SegmentButton_sort.Segment_newest`, buradaki `SegmentButton_locked.Segment_newest`'tir.

## SegmentButtonOwnStyle: Stil
`style` tek bir kontrolün geometrisini değiştirir: izin şekli (`shape`) ve yüksekliği (`height`), izin kenarıyla hap arasındaki boşluk (`trackPadding`), etiketin iki yanındaki boşluk (`segmentPadding`). Yalnızca verilen alanlar değişir; gerisi temanın stilinden gelir.

Hapın kendi şekli yoktur: izin şeklidir, her köşesi `trackPadding` kadar küçültülmüş. Böylece ikisinin köşeleri aynı merkezin çevresinde döner.

## SegmentButtonOwnLabelStyle: Kendi yazısıyla
Dar bir sütunda kendi yazısıyla: üç seçenek temanın `footnote` yazısıyla (`labelStyle`) sığar. Yazının rengi segmentindir: seçili olanınki ana renk, ötekilerinki sessiz.
