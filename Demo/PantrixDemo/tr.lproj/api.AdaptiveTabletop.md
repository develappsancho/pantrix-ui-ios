## PantrixTabletopLayout

> Content that is looked at and the controls that are touched, laid out for how a folding iPhone is held: on a table the content fills the half above the fold and the controls the half below, where the hands are.
Bakılan bir içerik ve ona dokunulan denetimler, katlanan bir iPhone'un nasıl tutulduğuna göre dizilir: masada içerik kat yerinin üstündeki yarıyı, denetimler ellerin olduğu alttaki yarıyı doldurur.

### content

> What is looked at, given how the two are laid out.
Bakılan; ikisinin nasıl dizildiği ona verilir.

### controls

> What is touched, given the same.
Dokunulan; ona da aynısı verilir.

### flatControls

> Where the controls are while no fold parts the room.
Yeri bir kat yeri ayırmazken denetimlerin nerede durduğu.

### tagKey

> The automation key: the layout is `TabletopLayout_<tagKey>`, and its parts `TabletopContent_<tagKey>` and `TabletopControls_<tagKey>`. Without one they have no tag.
Otomasyon anahtarı: düzen `TabletopLayout_<tagKey>`, parçaları `TabletopContent_<tagKey>` ve `TabletopControls_<tagKey>` olur. Verilmezse etiketleri yoktur.

## PantrixTabletopArrangement

> How a `PantrixTabletopLayout` lays out its two parts, as the fold of its room has it.
Bir `PantrixTabletopLayout`'un iki parçasını, yerinin kat yerine göre nasıl dizdiği.

### flat

> No fold parts the room.
Yeri bir kat yeri ayırmaz.

### tabletop

> A folding iPhone laid on a table: the content fills the half above the fold, the controls the half below.
Masaya konmuş katlanan bir iPhone: içerik kat yerinin üstündeki yarıyı, denetimler alttaki yarıyı doldurur.

### book

> One held like a book: the content before the fold, the controls past it.
Kitap gibi tutulan bir iPhone: içerik kat yerinden önce, denetimler sonra.

## PantrixTabletopControls

> Where a `PantrixTabletopLayout`'s controls are while no fold parts its room.
Yeri bir kat yeri ayırmazken bir `PantrixTabletopLayout`'un denetimlerinin nerede durduğu.

### below

> Under the content, as tall as they are.
İçeriğin altında, kendi yüksekliklerinde.

### overlay

> Over the content, at its bottom: the content takes the whole room, as a video's does.
İçeriğin üstünde, alt kısmında: bir videoda olduğu gibi içerik bütün yeri alır.
