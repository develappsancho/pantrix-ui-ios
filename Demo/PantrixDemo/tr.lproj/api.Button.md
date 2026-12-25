## PantrixButton

> A button.
Bir düğme.

> Its variant says how prominent it is and picks its colours, and its size its height, its padding and its label's type. Where a reader's larger type makes the label taller than that, the button grows with it. A button that may not be pressed takes SwiftUI's own `.disabled(_:)`.
Varyantı ne kadar öne çıktığını söyler ve renklerini seçer; boyutu yüksekliğini, iç boşluğunu ve etiketinin yazısını. Okuyucunun büyüttüğü yazı etiketi bundan yüksek yaptığında düğme de etiketle birlikte uzar. Basılamayacak bir düğme SwiftUI'ın kendi `.disabled(_:)`'ını alır.

> Makes a button with a text label, the form most buttons take.
Metin etiketli bir düğme kurar; düğmelerin çoğu bu biçimdedir.

### accessibilityLabel

> What a screen reader says in place of the label, where the label does not say what the button does.
Ekran okuyucunun etiketin yerine söylediği; etiketin düğmenin ne yaptığını söylemediği yerde.

### action

> What a press does.
Bir basışın yaptığı.

### colors

> The button's own colours, in place of its variant's.
Düğmenin kendi renkleri, varyantınınkilerin yerine.

### form

> The form the button submits: a press checks it first, and goes to what is wrong with it. The button shows that it is loading while the form is submitting.
Düğmenin gönderdiği form: bir basış önce onu doğrular ve yanlış olana gider. Form gönderilirken düğme yüklendiğini gösterir.

### fullWidth

> Whether the button is as wide as the room it is given, its content in the middle.
Düğmenin kendisine verilen yer kadar geniş olup olmadığı; içeriği ortada durur.

### inline

> Whether the button is words in a line, as a "Resend" under a field is: as low as its label and with no room at its sides. It keeps no room for a finger, so leave some around it.
Düğmenin bir satırdaki kelimeler olup olmadığı, bir alanın altındaki "Yeniden gönder" gibi: etiketi kadar alçak, yanlarında boşluk olmadan. Parmak için yer ayırmaz; çevresinde biraz boşluk bırak.

### leadingIcon

> What stands before the label.
Etiketin önünde duran.

### loading

> Whether the button shows a spinner in place of its leading icon and takes no press, while what it began is under way.
Düğmenin, başlattığı iş sürerken öndeki ikonunun yerine bir spinner gösterip basış almadığı.

### shape

> The button's shape: its style's unless given.
Düğmenin şekli: verilmezse stilininki.

### size

> The button's height, its padding and the type its label is set in.
Düğmenin yüksekliği, iç boşluğu ve etiketinin yazıldığı yazı.

### style

> This button's own changes to the theme's `PantrixButtonStyle`.
Bu düğmenin, temanın `PantrixButtonStyle`'ında yaptığı değişiklikler.

### tagKey

> The button's automation key: the button is `Button_<tagKey>`. Without one it has no tag.
Düğmenin otomasyon anahtarı: düğme `Button_<tagKey>` olur. Anahtar verilmezse etiketi olmaz.

### text

> The label.
Etiket.

### trailingIcon

> What stands after the label: an arrow, or a count.
Etiketin ardında duran: bir ok ya da bir sayı.

### variant

> How prominent the button is, and the colours that come with it.
Düğmenin ne kadar öne çıktığı ve onunla gelen renkler.

> Makes a button that holds what a text cannot say.
Bir metnin söyleyemeyeceğini tutan bir düğme kurar.

### accessibilityLabel

> What a screen reader says for the button, and all it says: what the button holds is drawn, and not read after it.
Ekran okuyucunun düğme için söylediği ve söylediğinin tamamı: düğmenin içindekiler çizilir, ardından okunmaz.

### content

> What the button holds, one after another in a row.
Düğmenin içindekiler, bir satırda art arda.

### form

> The form the button submits: a press checks it first, and goes to what is wrong with it.
Düğmenin gönderdiği form: bir basış önce onu doğrular ve yanlış olana gider.

### loading

> Whether the button takes no press while what it began is under way. What it shows meanwhile is up to its content.
Düğmenin, başlattığı iş sürerken basış almayıp almadığı. O sırada ne göstereceği içeriğine kalmıştır.

## PantrixButtonVariant

> How prominent a button is.
Bir düğmenin ne kadar öne çıktığı.

> Four of them are a ladder, each one quieter than the one above it: `solid` is filled in the role's colour, `soft` in the role's pale container, `outline` has no fill and an edge, and `text` has neither. Go down it until the button stops competing with what is around it.
Dördü bir merdivendir, her biri üstündekinden daha sakindir: `solid` rolün renginde, `soft` rolün soluk container'ında doludur, `outline`'ın dolgusu yoktur ve bir kenarı vardır, `text`'in ikisi de yoktur. Düğme çevresindekilerle yarışmayı bırakana kadar aşağı in.

### solid

> The one primary action on a screen.
Bir ekrandaki tek ana iş.

### outline

> Secondary on a busy surface, where a filled shape would compete.
Kalabalık bir yüzeyde ikincil iş; dolu bir şeklin çevresiyle yarışacağı yerde.

### soft

> Secondary, still clearly a button: a pale fill in the role's container colour.
İkincil, ama yine açıkça bir düğme: rolün container renginde soluk bir dolgu.

### subtle

> `soft` with a faint edge, so that the shape still shows where the pale fill alone would fade into what is around it.
Silik bir kenarı olan `soft`: soluk dolgunun tek başına çevresine karışacağı yerde şekil yine görünür.

### text

> Tertiary, such as a toolbar's action or "Cancel": no surface at all.
Üçüncül, bir araç çubuğunun işi ya da "Vazgeç" gibi: hiç yüzeyi yoktur.

### destructive

> Destructive and irreversible. It is never the only action in a dialog.
Yıkıcı ve geri alınamaz. Hiçbir zaman bir dialog'daki tek iş değildir.

### colors

> The variant's colours, from the theme's `primary` role, and from `danger` for `destructive`: what a button is drawn in unless it is given others.
Varyantın renkleri: temanın `primary` rolünden, `destructive` için `danger` rolünden. Başkaları verilmeyen bir düğme bunlarla çizilir.

### colors theme

> The theme's colours.
Temanın renkleri.

### colors written

> What is written on the fill the button stands on, or nil on the theme's own grounds. A button with no fill of its own, `outline` and `text`, is written as that is.
Düğmenin üstünde durduğu dolguda yazılanın rengi; temanın kendi zeminlerinde nil. Kendi dolgusu olmayan bir düğme, `outline` ve `text`, onun gibi yazılır.

## PantrixButtonSize

> How tall a button is: five heights, eight points apart, from 24 to 56.
Bir düğmenin ne kadar yüksek olduğu: beş yükseklik, sekizer punto arayla, 24'ten 56'ya.

### extraSmall

> 24 points tall: inside a dense table row, or beside a field.
24 punto yüksekliğinde: sık bir tablo satırının içinde ya da bir alanın yanında.

### small

> 32 points tall.
32 punto yüksekliğinde.

### medium

> 40 points tall: the one to reach for.
40 punto yüksekliğinde: ilk başvurulacak olan.

### large

> 48 points tall.
48 punto yüksekliğinde.

### extraLarge

> 56 points tall: the single action a phone's screen is built around.
56 punto yüksekliğinde: bir telefon ekranının çevresinde kurulduğu tek iş.

## PantrixButtonColors

> What a button is painted with. `PantrixButtonVariant.colors(in:on:)` gives a variant's in the theme's `primary`, and `PantrixColor.buttonColors(_:)` the same prominences in any role.
Bir düğmenin boyandığı renkler. `PantrixButtonVariant.colors(in:on:)` bir varyantın temanın `primary`'sindeki renklerini, `PantrixColor.buttonColors(_:)` aynı öne çıkma derecelerini herhangi bir rolde verir.

### border

> The edge's colour, or nil for a button without one.
Kenarın rengi; kenarı olmayan bir düğme için nil.

### content

> The label's and the icon's colour.
Etiketin ve ikonun rengi.

### container

> The fill: clear for an outlined button and one that is a text.
Dolgu: çerçeveli düğmede ve metin düğmesinde saydam.

## PantrixButtonStyle

> `PantrixButton`'s geometry: its shape, its answer to a press, and a height, a padding, an icon size and a label's type for each size.
`PantrixButton`'ın geometrisi: şekli, bir basışa yanıtı ve her boyut için bir yükseklik, bir iç boşluk, bir ikon boyutu ve etiketin yazısı.

> An icon button has a style of its own, `PantrixIconButtonStyle`. One that stands in a row of text buttons takes this one's sizes, so that it is as tall as they are.
İkon düğmesinin kendi stili vardır, `PantrixIconButtonStyle`. Metin düğmelerinin bir satırında duran bir ikon düğmesi, onlar kadar yüksek olsun diye bu stilin boyutlarını alır.

> A style that sets what it is given of `shape`, `pressedScale`, `solidShadow`, `outlineShadow` and `borderDash`, and of the sizes `extraSmall`, `small`, `medium`, `large` and `extraLarge`.
Şunlardan verilenleri belirleyen bir stil: `shape`, `pressedScale`, `solidShadow`, `outlineShadow` ve `borderDash`; boyutlardan da `extraSmall`, `small`, `medium`, `large` ve `extraLarge`.

### shape

> The button's shape.
Düğmenin şekli.

### pressedScale

> How large the button is while it is pressed: 1 for no change, where the cover alone tells of the press.
Düğmenin basılıyken ne kadar büyük olduğu: değişmemesi için 1; o zaman basışı yalnızca üstüne serilen örtü söyler.

### extraSmall

> The geometry of a button 24 points tall.
24 punto yüksekliğinde bir düğmenin geometrisi.

### small

> The geometry of a button 32 points tall.
32 punto yüksekliğinde bir düğmenin geometrisi.

### medium

> The geometry of a button 40 points tall.
40 punto yüksekliğinde bir düğmenin geometrisi.

### large

> The geometry of a button 48 points tall.
48 punto yüksekliğinde bir düğmenin geometrisi.

### extraLarge

> The geometry of a button 56 points tall.
56 punto yüksekliğinde bir düğmenin geometrisi.

### solidShadow

> The shadow under a solid button that can be pressed, in the button's own fill at the opacity of each layer's colour: none on Pantrix's own. A design whose main buttons glow in their colour gives it.
Basılabilen dolu bir düğmenin altındaki gölge; düğmenin kendi dolgusuyla, her katmanın renginin opaklığında çizilir: Pantrix'in kendisinde yoktur. Ana düğmeleri kendi renklerinde parlayan bir tasarım verir.

### outlineShadow

> The shadow under an outlined button that can be pressed, in its layers' own colours: none on Pantrix's own.
Basılabilen çerçeveli bir düğmenin altındaki gölge, katmanlarının kendi renklerinde: Pantrix'in kendisinde yoktur.

### borderDash

> How the edge of a button that has one is broken into dashes, or nil for a solid edge.
Kenarı olan bir düğmenin kenarının kesiklere nasıl bölündüğü; düz bir kenar için nil.

## PantrixButtonSizeStyle

> One button size's height, horizontal padding, icon size and label's type.
Tek bir düğme boyutunun yüksekliği, yatay iç boşluğu, ikon boyutu ve etiketinin yazısı.

> A style that sets what it is given of `height`, `horizontalPadding`, `iconSize`, `labelRole` and `labelWeight`.
Şunlardan verilenleri belirleyen bir stil: `height`, `horizontalPadding`, `iconSize`, `labelRole` ve `labelWeight`.

### height

> The button's height.
Düğmenin yüksekliği.

### horizontalPadding

> The space between the button's sides and its content.
Düğmenin yanları ile içeriği arasındaki boşluk.

### iconSize

> The size of a button's spinner while it loads, and of the icon of an icon button that stands among text buttons of this style. An icon put in a button's own slot is as large as it is made.
Yüklenirken bir düğmenin spinner'ının ve bu stilin metin düğmeleri arasında duran bir ikon düğmesinin ikonunun boyutu. Bir düğmenin kendi yuvasına konan ikon, yapıldığı kadar büyüktür.

### labelRole

> The step of the type scale the label takes its size and its line from.
Etiketin boyutunu ve satır yüksekliğini aldığı yazı ölçeği basamağı.

### labelWeight

> The label's weight: the theme's `label` weight at every size unless given.
Etiketin kalınlığı: verilmezse her boyutta temanın `label` kalınlığı.
