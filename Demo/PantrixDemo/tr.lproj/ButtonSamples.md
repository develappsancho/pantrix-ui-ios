Bir işi başlatan düğme: kaydet, gönder, sil. Bir ekranın en çok basılan bileşenidir. Köşeleri orta yuvarlaktır, temanın `shapes.md`'si, ve basılıyken biraz küçülür.

- **Altı varyant.** `variant` düğmenin ne kadar öne çıktığını söyler: ekrandaki tek ana iş `.solid`, ikincil işler `.outline`, `.soft` ve `.subtle`, üçüncül işler `.text`, geri alınamayan iş `.destructive`.
- **Beş boyut.** `size` yüksekliği, iç boşluğu ve etiketin yazı stilini birlikte seçer: 24 puntodan 56 puntoya, 8'er arayla. Yükseklik en az yüksekliktir: Dynamic Type yazıyı büyütünce düğme etiketiyle birlikte uzar. Bir tema her boyutun etiketini `PantrixButtonSizeStyle`'ın `labelRole`'üyle ölçeğin başka bir basamağına, `labelWeight`'iyle başka bir kalınlığa taşır.
- **İkonlar.** `leadingIcon` etiketin önünde, `trailingIcon` arkasında durur ve ikisi de etiketin rengini alır.
- **Yükleniyor.** `loading` öndeki ikonun yerine bir spinner koyar ve iş bitene kadar basışları durdurur.
- **Satır içi.** `inline` düğmeyi bir satırdaki kelimeler kadar alçak, yanlarında boşluksuz çizer: bir kod alanının altındaki "Yeniden gönder" ya da bir kartın üstündeki "← Geri". Parmak için yer ayırmaz; çevresinde biraz boşluk bırakılır.
- **Form.** `form` verilen düğmeye basılınca önce form doğrulanır: bir alan geçersizken iş çalışmaz, o alan odağı alır. Form gönderilirken düğme kendiliğinden yükleniyor görünür.
- **Her rolde.** Varsayılan renk temanın `primary` rolüdür, `.destructive`'te `danger` rolü; `PantrixColor.buttonColors(_:)` aynı varyantı başka bir rolde, `PantrixButtonColors` tamamen kendi renginde verir.
- **Kendi içeriği.** Etiket yerine bir içerik alan ikinci bir `PantrixButton` vardır: bir sayaç, iki satır, bir rozet. Onda `accessibilityLabel` zorunludur.
- **Erişilebilirlik.** `accessibilityLabel` etiketin yerine okunur, ardından değil: yalnızca etiket düğmenin ne yaptığını söylemiyorsa verilir, "+" gibi.

## ButtonVariants: Varyantlar
`variant` düğmenin rengini ve ne kadar öne çıktığını seçer. Bir ekranda tek bir `.solid` olur: göz önce ona gider. `.outline`, `.soft` ve `.subtle` ikincil işlerdir; `.text` bir yüzeyi olmayan üçüncül iştir, "Vazgeç" gibi. `.destructive` geri alınamayan işi söyler ve bir dialog'un tek düğmesi olmaz.

## ButtonSizes: Boyutlar
`size` beş yükseklikten birini seçer: 24, 32, 40, 48 ve 56 punto. Varsayılan `.medium`'dur. İki uç belirli yerler içindir: `.extraSmall` sık bir tablo satırında ya da bir alanın yanında, `.extraLarge` bir telefon ekranının etrafında kurulduğu tek işte.

Yükseklik düğmenin en az yüksekliğidir. Dynamic Type etiketi düğmeden uzun yaparsa düğme onunla birlikte uzar ve etiket kesilmez.

## ButtonIcons: İkonlu düğmeler
`leadingIcon` etiketin önünde, `trailingIcon` arkasında durur. İkonun rengi verilmez: düğmenin içerik rengini kendiliğinden alır. Süs olduğu için ona `accessibilityLabel` verilmez; VoiceOver yalnızca etiketi okur.

## ButtonLoadingAndDisabled: Yükleniyor ve devre dışı
`loading` öndeki ikonun yerine bir spinner koyar ve iş bitene kadar basışları durdurur: aynı iş iki kez başlamaz. "Kaydet"e bas: iki saniye yükleniyor görünür, sonra uygulamanın snackbar'ı haber verir.

SwiftUI'ın kendi `.disabled(true)`'su düğmeyi soluk çizer ve düğme basış almaz. İkisi aynı şey değildir: yüklenen düğme bir işin sürdüğünü, devre dışı olan işin şu an yapılamayacağını söyler.

## ButtonInline: Satır içi
`inline` düğmeyi bir satırdaki kelimeler yapar: etiketi ve ikonu kadar alçaktır, yanlarında boşluk yoktur, böylece kelimeleri yanındaki metnin durduğu yerde durur. Parmak için yer ayırmaz ve çevresindekileri itmez: çevresinde biraz boşluk bırak. Varyantı `.text`'tir, `size` etiketinin yazısını seçer; `loading` onda da çalışır.

## ButtonFullWidth: Tam genişlik
`fullWidth` düğmeyi bulunduğu yerin genişliğine yayar: bir formun altındaki gönder düğmesi, bir sheet'in iki düğmesi. Burada sütun en fazla 360 punto genişliğindedir, düğmeler onu doldurur.

## ButtonRolesAndOwnColors: Başka bir rolde ve kendi renginde
Bir varyantın renkleri temanın `primary` rolünden gelir, `.destructive`'inkiler `danger` rolünden. `PantrixColor.buttonColors(_:)` aynı varyantı başka bir rolde verir: ilk dört düğme `success` rolünde dört varyanttır.

Son düğmenin rengi temanın hiçbir rolünde yok: `PantrixButtonColors` dolguyu, içeriğin rengini ve istenirse kenarı doğrudan alır.

## ButtonShapeAndStyle: Şekil ve stil
`shape` tek bir düğmenin köşelerini değiştirir: temanın şekillerinden biri ya da herhangi bir `PantrixShape`. `style` ise düğmenin geometrisini ve etiketinin yazısını değiştirir: burada `pressedScale` ile basılıyken ötekilerden daha çok küçülen bir düğme ve `PantrixButtonSizeStyle(labelWeight: .bold)` ile etiketi kalın yazılan bir düğme. Yalnızca verilen alanlar değişir, gerisi temanın stilinden gelir.

`PantrixButtonStyle(borderDash: …)` kenarı olan bir düğmenin kenarını kesik çizer: bir listenin altında yeni bir şey ekleyen, tam genişlikte "Adım ekle" gibi.

## ButtonOwnContent: Kendi içeriği
Etiket yerine içerik alan `PantrixButton`: içerik bir satırda yan yana durur ve düğmenin içerik rengiyle çizilir. Burada etiketin yanında basıldıkça artan bir sayaç var.

Bu biçimde `accessibilityLabel` zorunludur: düğmenin içinde ne olursa olsun VoiceOver tek bir cümle okur, "Beğen, 12 beğeni".

## ButtonSubmitsAForm: Bir formu gönderen düğme
`form` verilen düğme formun gönder düğmesidir. Basılınca önce form doğrulanır: alan boşken iş çalışmaz, alan hatasını gösterir ve odağı alır. Form geçerliyse `form.submit` çalışır ve o sürerken düğme kendiliğinden yükleniyor görünür: `loading` ayrıca verilmez.

Alanı boş bırakıp "Davet et"e bas, sonra bir ad yazıp yeniden dene.
