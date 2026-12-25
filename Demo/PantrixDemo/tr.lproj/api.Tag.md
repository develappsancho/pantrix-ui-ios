## PantrixTag

> A short label on a piece of data: a status, a category, a version.
Bir verinin üstündeki kısa bir etiket: bir durum, bir kategori, bir sürüm.

> A tag is read. Something that is removed or chosen is a chip, and a count or a dot on another element is a badge. Pressed by nothing, a tag takes no touch target and is lower than a chip: it stands inside a row without taking it over. Given an `action`, a tag that says how something stands also opens what changes it, a menu of the choices, with a chevron as its `trailingIcon`. It keeps its own size, so that a tight row keeps its height, and is pressed from a little past its edges, as far as a finger needs.
Bir etiket okunur. Kaldırılan ya da seçilen şey bir çip, başka bir öğenin üstündeki sayı ya da nokta bir rozettir. Basılmayan bir etiketin dokunma hedefi yoktur ve bir çipten alçaktır: bir satırın içinde satırı ele geçirmeden durur. `action` verilince, bir şeyin durumunu söyleyen etiket onu değiştireni de açar: seçeneklerin bir menüsünü, `trailingIcon`'u olarak bir okla. Kendi boyutunu korur, sıkışık bir satır da böylece yüksekliğini korur; kenarlarının biraz dışından da, bir parmağa gerektiği kadar, basılır.

> The words carry the meaning, not the colour: "Overdue" in the danger tone says the same to someone who cannot see that it is red.
Anlamı renk değil sözler taşır: tehlike tonundaki "Gecikmiş", kırmızı olduğunu göremeyen birine de aynı şeyi söyler.

### accessibilityLabel

> What a screen reader says for the tag in place of its words.
Ekran okuyucunun etiket için sözlerinin yerine söylediği şey.

### action

> Runs when the tag is pressed, which makes it a button. Nil is a tag that is only read.
Etikete basılınca çalışır, bu da onu bir düğme yapar. nil, yalnızca okunan bir etikettir.

### colors

> The tag's own colours, in place of its tone's.
Etiketin kendi renkleri, tonununkilerin yerine.

### dot

> Whether a small disc in the role's full colour stands before the words, where there is no `icon`: a status a row is in.
`icon` olmadığında sözlerin önünde rolün dolu renginde küçük bir daire durup durmadığı: bir satırın içinde bulunduğu durum.

### icon

> What stands before the words, in their colour. It says nothing to a screen reader.
Sözlerin önünde, onların renginde duran şey. Ekran okuyucuya bir şey söylemez.

### leading

> What stands before the words in place of `icon` and `dot`: a mark of the app's own, as a workspace's initials on a small tile. It has its own size, and the tag grows to hold it.
`icon` ve `dot`'un yerine sözlerin önünde duran şey: uygulamanın kendi işareti, küçük bir karonun üstünde bir çalışma alanının baş harfleri gibi. Kendi boyutundadır, etiket onu tutmak için büyür.

### pulse

> Whether a ring grows out of the dot and fades, again and again: the mark of something live. It takes no room, and is not drawn while less motion is asked for.
Noktadan bir halkanın tekrar tekrar büyüyüp solup solmadığı: canlı bir şeyin işareti. Yer kaplamaz ve daha az hareket istendiğinde çizilmez.

### size

> How large the tag is.
Etiketin ne kadar büyük olduğu.

### style

> This tag's own changes to the theme's `PantrixTagStyle`.
Bu etiketin, temanın `PantrixTagStyle`'ında yaptığı değişiklikler.

### tagKey

> The tag's automation key: it is `Tag_<tagKey>`. Without one it has no tag.
Etiketin otomasyon anahtarı: `Tag_<tagKey>` olur. Verilmezse otomasyon etiketi yoktur.

### text

> What the tag says: a word or two, on one line that is cut where the room ends.
Etiketin söylediği şey: yer bittiği yerde kesilen tek satırda bir iki söz.

### textStyle

> What the words are set in, over their size's type, as a type of the app's own in capitals is. Its colour is not used: that is the tag's.
Sözlerin, boyutlarının yazısının üstüne gelen yazısı; uygulamanın büyük harfli kendi yazısı gibi. Rengi kullanılmaz: renk etiketinkidir.

### tone

> The colour role the tag is drawn in.
Etiketin çizildiği renk rolü.

### trailingIcon

> What stands after the words, in their colour: the chevron of a tag that opens a menu.
Sözlerden sonra, onların renginde duran şey: bir menü açan etiketin oku.

### variant

> How much of the role the tag wears.
Etiketin rolün ne kadarını giydiği.

## PantrixTagTone

> What a tag means: one of the theme's colour roles, so that a brand changes every tag at once.
Bir etiketin ne anlattığı: temanın renk rollerinden biri, böylece bir marka bütün etiketleri bir kerede değiştirir.

> The tone chooses the role, and `PantrixTagVariant` how much of it the tag wears. A tone says nothing by itself: a screen reader hears the tag's words and not its colour, so what the colour means has to be in the words.
Ton rolü, `PantrixTagVariant` etiketin rolün ne kadarını giydiğini seçer. Bir ton kendi başına bir şey söylemez: ekran okuyucu etiketin rengini değil sözlerini duyar, bu yüzden rengin anlattığı sözlerde de olmalıdır.

### primary

> The brand's colour: the tag that matters most in a row of them.
Markanın rengi: bir sıradaki etiketlerin en önemlisi.

### info

> Something worth knowing that is neither good nor bad: a type, a channel.
Ne iyi ne kötü, bilinmeye değer bir şey: bir tür, bir kanal.

### success

> Something that worked or is well: paid, in stock, passing.
İşe yarayan ya da yolunda olan bir şey: ödendi, stokta, geçiyor.

### warning

> Something to look at before it becomes a problem: expiring, low stock.
Sorun olmadan önce bakılacak bir şey: süresi doluyor, az stok.

### danger

> Something that failed or cannot be undone: overdue, rejected.
Başarısız olan ya da geri alınamayan bir şey: gecikmiş, reddedildi.

### neutral

> A category with no judgement in it: a topic, a version.
İçinde bir yargı olmayan bir kategori: bir konu, bir sürüm.

## PantrixTagVariant

> How much of the page a tag takes: its weight, not its meaning.
Bir etiketin sayfadan ne kadar yer aldığı: anlamı değil, ağırlığı.

### soft

> The role's pale fill, written in the colour the theme pairs with it: read without shouting.
Rolün soluk dolgusu, temanın onunla eşlediği renkle yazılır: bağırmadan okunur.

### solid

> The role's full colour, written in its pair: for the one state a row is about.
Rolün dolu rengi, eşiyle yazılır: bir satırın asıl durumu için.

### outline

> No fill, and an edge and the words in the role's full colour: for a page that has colour in it already. On a fill that is not the theme's ground, the edge and the words are in what is written there.
Dolgusuz; kenar ve sözler rolün dolu renginde: içinde zaten renk olan bir sayfa için. Temanın zemini olmayan bir dolgunun üstünde kenar ve sözler orada yazılan renktedir.

## PantrixTagSize

> How large a tag is: its height, the room round its words, its icon and dot, and its words' type.
Bir etiketin ne kadar büyük olduğu: yüksekliği, sözlerinin çevresindeki boşluk, ikonu ve noktası, sözlerinin yazısı.

### extraSmall

> The smallest tag: a state set in capitals beside a name.
En küçük etiket: bir adın yanında büyük harflerle yazılmış bir durum.

### small

> A small tag: a role or a count beside a name.
Küçük bir etiket: bir adın yanında bir rol ya da bir sayı.

### medium

> The tag of a row or a cell: what a tag is unless told.
Bir satırın ya da hücrenin etiketi: başka söylenmedikçe bir etiket budur.

### large

> A large tag, which stands alone over a pane or beside a page's title.
Büyük bir etiket; bir panelin üstünde ya da bir sayfanın başlığının yanında tek başına durur.

## PantrixTagStyle

> `PantrixTag`'s geometry: its corners, its edge, and a height, room, icon, dot and type for each `PantrixTagSize`.
`PantrixTag`'in geometrisi: köşeleri, kenarı ve her `PantrixTagSize` için bir yükseklik, boşluk, ikon, nokta ve yazı.

> A tag is lower than a chip, as a chip is pressed and a tag is read, and round at its ends as iOS's own labels are.
Bir etiket bir çipten alçaktır, çünkü çipe basılır, etiket okunur; iOS'un kendi etiketleri gibi uçları yuvarlaktır.

> A style that sets what it is given of `shape`, `borderWidth`, `extraSmall`, `small`, `medium`, `large` and `borderDash`.
Şunlardan verilenleri belirleyen bir stil: `shape`, `borderWidth`, `extraSmall`, `small`, `medium`, `large` ve `borderDash`.

### shape

> The tag's corners.
Etiketin köşeleri.

### borderWidth

> How thick the edge of an outlined tag is, and one given in `PantrixTagColors`.
Dolgusuz bir etiketin kenarının ve `PantrixTagColors`'ta verilen bir kenarın kalınlığı.

### extraSmall

> The smallest tag.
En küçük etiket.

### small

> A small tag.
Küçük bir etiket.

### medium

> The tag of a row or a cell.
Bir satırın ya da hücrenin etiketi.

### large

> A large tag.
Büyük bir etiket.

### borderDash

> How the edge is broken into dashes, or nil for a solid one: a tag that marks what is not quite the real thing, a draft, can be set apart by it.
Kenarın nasıl kesiklere bölündüğü, düz kenar için nil: tam olarak gerçeği olmayan bir şeyi, bir taslağı işaretleyen etiket bununla ayrılabilir.

### scaled

> Each size's height and room follow the density. The edge and the corners do not.
Her boyutun yüksekliği ve boşluğu yoğunluğu izler. Kenar ve köşeler izlemez.

## PantrixTagSizeStyle

> One `PantrixTagSize`'s geometry and type.
Bir `PantrixTagSize`'ın geometrisi ve yazısı.

> A style that sets what it is given of `height`, `horizontalPadding`, `iconPadding`, `iconSize`, `dotSize`, `textRole` and `textWeight`.
Şunlardan verilenleri belirleyen bir stil: `height`, `horizontalPadding`, `iconPadding`, `iconSize`, `dotSize`, `textRole` ve `textWeight`.

### height

> The least height of a tag. A larger type makes it taller.
Bir etiketin en az yüksekliği. Daha büyük bir yazı onu uzatır.

### horizontalPadding

> The room between the tag's sides and what it holds.
Etiketin yanlarıyla içindekiler arasındaki boşluk.

### iconPadding

> The room between the icon or the dot and the words.
İkon ya da nokta ile sözler arasındaki boşluk.

### iconSize

> How large the icon is.
İkonun ne kadar büyük olduğu.

### dotSize

> How large the dot is.
Noktanın ne kadar büyük olduğu.

### textRole

> The step of the type scale the words are set in.
Sözlerin yazıldığı yazı ölçeğinin basamağı.

### textWeight

> The words' weight: their role's own unless given.
Sözlerin kalınlığı: verilmezse rollerinin kendi kalınlığı.

### scaled

> The height and the room follow the density. The icon, the dot and the type do not.
Yükseklik ve boşluk yoğunluğu izler. İkon, nokta ve yazı izlemez.

## PantrixTagColors

> What a `PantrixTag` is painted with, in place of its tone's colours: a colour that is set is used, and one that is left out stays the tone's.
Bir `PantrixTag`'in, tonunun renkleri yerine neyle boyandığı: verilen renk kullanılır, verilmeyen tonunki kalır.

> A `container` that is one of the theme's role colours brings the colour the theme pairs with it for the words, the icon and the dot, unless those are given too. A fill no role has does not: what reads on it is the caller's to give.
Temanın rol renklerinden biri olan bir `container`, sözler, ikon ve nokta için temanın onunla eşlediği rengi getirir; onlar da verilmişse verilenler kullanılır. Hiçbir rolün olmayan bir dolgu renk getirmez: üstünde neyin okunacağını çağıran verir.

> Colours that set what they are given of `container`, `content`, `border` and `dot`.
`container`, `content`, `border` ve `dot`'tan verilenleri belirleyen renkler.

### container

> The tag's fill: the role's `container` in a soft tag, its `color` in a solid one, and none in an outlined one.
Etiketin dolgusu: yumuşak bir etikette rolün `container`'ı, dolu bir etikette `color`'ı; dolgusuz bir etikette yoktur.

### content

> The words and the icon: the colour that reads on `container`. An outlined tag on a fill that is not the theme's ground is written in what is written there.
Sözler ve ikon: `container`'ın üstünde okunan renk. Temanın zemini olmayan bir dolgunun üstündeki dolgusuz etiket orada yazılan renkle yazılır.

### border

> The tag's edge: an outlined tag has one in its `content`, and a tag of another variant where it is given here.
Etiketin kenarı: dolgusuz bir etiketin kenarı `content`'inin rengindedir, başka biçimdeki bir etiketin kenarı burada verilirse olur.

### dot

> The dot: the role's `color`, and on the role's full colour its `onColor`.
Nokta: rolün `color`'ı, rolün dolu renginin üstünde ise `onColor`'ı.
