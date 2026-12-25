## PantrixShowcaseScaffold

> A screen with a form on one side and something to show on the other: signing in, signing up, a first run.
Bir yanında form, öbür yanında gösterilecek bir şey olan bir ekran: giriş, kayıt, ilk açılış.

> The showcase is there from as wide as `showcaseFrom` on, and the form has the window to itself below that. In a window as wide as a large one both stand in a card. A device folded like a book has one on each half. The form scrolls where it does not fit, and stays clear of the keyboard.
Vitrin `showcaseFrom` genişliğinden itibaren vardır; daha darda pencere yalnız formundur. Large bir pencere kadar geniş bir pencerede ikisi bir kartın içinde durur. Kitap gibi katlanan bir cihazda her yarıda biri vardır. Form sığmadığı yerde kayar ve klavyeden uzak kalır.

> What the slots of the form's side hold is told whether the showcase is shown, for a logo that stands in the header only where there is no showcase to have it.
Form tarafının yuvalarındakilere vitrinin gösterilip gösterilmediği söylenir: yalnız onu taşıyacak bir vitrin yokken başlıkta duran bir logo için.

### backdrop

> What is behind the card.
Kartın arkasındaki.

### bottomBar

> What stands in a row at the foot of the form's side.
Form tarafının dibinde bir satırda duran.

### colors

> The scaffold's own colours, in place of the theme's.
Scaffold'un kendi renkleri, temanınkilerin yerine.

### content

> The form.
Form.

### footer

> What stands under it.
Formun altında duran.

### formLayout

> Where the form's parts stand down its side.
Formun parçalarının, tarafında yukarıdan aşağıya nerede durduğu.

### frame

> Whether the scaffold stands in a card where the window is wide.
Pencere genişken scaffold'un bir kartta durup durmadığı.

### header

> What stands above the form.
Formun üstünde duran.

### scrim

> What is laid over the showcase's background.
Vitrinin zemininin üstüne serilen.

### showcase

> What there is to show.
Gösterilecek olan.

### showcaseBackground

> What is behind it, to the showcase's edges: a picture.
Vitrinin arkasında, kenarlarına kadar uzanan: bir resim.

### showcaseFrom

> From how wide a scaffold on the showcase is shown.
Scaffold'un hangi genişliğinden itibaren vitrinin gösterildiği.

### showcaseSide

> Which side the showcase stands on.
Vitrinin hangi yanda durduğu.

### style

> This scaffold's own changes to the theme's `PantrixShowcaseScaffoldStyle`.
Bu scaffold'un, temanın `PantrixShowcaseScaffoldStyle`'ında yaptığı değişiklikler.

### tagKey

> The scaffold's automation key: it is `ShowcaseScaffold_<tagKey>`, its sides `Pane_form` and `Pane_showcase` and its bars `Bar_top` and `Bar_bottom` inside it, and what it holds is tagged after it.
Scaffold'un otomasyon anahtarı: scaffold `ShowcaseScaffold_<tagKey>`, onun içinde tarafları `Pane_form` ve `Pane_showcase`, bar'ları `Bar_top` ve `Bar_bottom` olur; tuttukları da onun ardından etiketlenir.

### title

> The screen's name, which a screen reader says as it comes, or nil for none.
Ekranın adı; ekran gelirken ekran okuyucu onu söyler. Yoksa nil.

### topBar

> What stands in a row over the form: a way back, a choice of language.
Formun üstünde bir satırda duran: bir geri dönüş yolu, bir dil seçimi.

## PantrixShowcaseSide

> Which side of a `PantrixShowcaseScaffold` its showcase stands on.
Bir `PantrixShowcaseScaffold`'un vitrininin hangi yanda durduğu.

### start

> The leading side.
Baştaki yan.

### end

> The trailing side.
Sondaki yan.

## PantrixShowcaseFrame

> How a `PantrixShowcaseScaffold` stands in its window.
Bir `PantrixShowcaseScaffold`'un penceresinde nasıl durduğu.

### adaptive

> In a card in the middle of a window as wide as a large one, and to the edges of a narrower one.
Large bir pencere kadar geniş bir pencerenin ortasında bir kartta, daha darının kenarlarına kadar.

### edge

> To the window's edges, however wide it is.
Ne kadar geniş olursa olsun pencerenin kenarlarına kadar.

## PantrixShowcaseFormLayout

> Where the parts of a `PantrixShowcaseScaffold`'s form stand down its side.
Bir `PantrixShowcaseScaffold`'un formunun parçalarının, tarafında yukarıdan aşağıya nerede durduğu.

### centered

> Together, in the middle.
Bir arada, ortada.

### spread

> The header at the top, the footer at the bottom and the form in the middle of what is left.
Başlık yukarıda, altlık dipte, form kalan yerin ortasında.

## PantrixShowcaseScrim

> What is laid over a `PantrixShowcaseScaffold`'s background, so that what is written on it reads.
Üstüne yazılan okunsun diye bir `PantrixShowcaseScaffold`'un zemininin üstüne serilen.

### none

> Nothing.
Hiçbir şey.

### bottom

> A shade that deepens towards the bottom.
Aşağıya doğru koyulaşan bir gölge.

### full

> One shade over all of it.
Tamamının üstünde tek bir gölge.

## PantrixShowcaseScaffoldStyle

> `PantrixShowcaseScaffold`'s geometry: how the window is shared, and the room round the form and the showcase.
`PantrixShowcaseScaffold`'un geometrisi: pencerenin nasıl paylaşıldığı, formun ve vitrinin çevresindeki boşluk.

> A style that sets what it is given of `showcaseShare`, `formMaxWidth`, `formPadding`, `sectionGap`, `showcasePadding`, `showcaseInset`, `showcaseShape`, `cardMaxWidth`, `cardMaxHeight`, `cardMargin`, `cardShape`, `cardElevation` and `barPadding`.
Şunlardan verilenleri belirleyen bir stil: `showcaseShare`, `formMaxWidth`, `formPadding`, `sectionGap`, `showcasePadding`, `showcaseInset`, `showcaseShape`, `cardMaxWidth`, `cardMaxHeight`, `cardMargin`, `cardShape`, `cardElevation` ve `barPadding`.

### showcaseShare

> The share of the width the showcase takes, between nought and one.
Vitrinin aldığı genişlik payı, sıfır ile bir arasında.

### formMaxWidth

> The widest the form is.
Formun en geniş hâli.

### formPadding

> The room round the form.
Formun çevresindeki boşluk.

### sectionGap

> The room between the header, the form and the footer.
Başlık, form ve altlık arasındaki boşluk.

### showcasePadding

> The room round what the showcase holds.
Vitrinin tuttuklarının çevresindeki boşluk.

### showcaseInset

> The room round the showcase itself: with some it is a panel, and with none it runs to the edges.
Vitrinin kendi çevresindeki boşluk: varsa vitrin bir paneldir, yoksa kenarlara kadar uzanır.

### showcaseShape

> The corners of a showcase that is a panel.
Panel olan bir vitrinin köşeleri.

### cardMaxWidth

> The widest the card is.
Kartın en geniş hâli.

### cardMaxHeight

> The tallest the card is.
Kartın en yüksek hâli.

### cardMargin

> The room round the card.
Kartın çevresindeki boşluk.

### cardElevation

> How far the card stands off the backdrop.
Kartın arkasındakinden ne kadar yükseldiği.

### barPadding

> The room above what a bar holds and below it.
Bir bar'ın tuttuklarının üstündeki ve altındaki boşluk.

## PantrixShowcaseScaffoldColors

> What a `PantrixShowcaseScaffold` is painted with, for one that does not take the theme's colours: a colour that is set is used, and one that is left out stays the theme's.
Temanın renklerini almayan bir `PantrixShowcaseScaffold`'un boyandığı renkler: verilen renk kullanılır, verilmeyen temanınki kalır.

> Colours that set what they are given of `showcase`, `showcaseContent`, `form`, `backdrop` and `scrim`.
`showcase`, `showcaseContent`, `form`, `backdrop` ve `scrim` renklerinden verilenleri belirleyen renkler.

### showcase

> The showcase's fill: the primary role's `color`.
Vitrinin dolgusu: birincil rolün `color`'ı.

### showcaseContent

> What is written on it: what the theme writes on that fill.
Üstüne yazılanın rengi: temanın o dolgunun üstüne yazdığı.

### form

> The form's fill, and the card's: the theme's `surface`.
Formun ve kartın dolgusu: temanın `surface`'ı.

### backdrop

> What is round the card: the theme's `background`.
Kartın çevresindeki: temanın `background`'u.

### scrim

> The shade over the showcase's background: the theme's `scrim`.
Vitrinin zemininin üstündeki gölge: temanın `scrim`'i.
