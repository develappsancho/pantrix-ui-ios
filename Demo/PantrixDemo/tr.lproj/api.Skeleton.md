## PantrixSkeleton

> A block that stands where something is still loading: as large as it is given room for, `.frame(width: 120, height: 16)`.
Bir şey yüklenirken onun yerinde duran bir blok: kendisine verilen yer kadar büyüktür, `.frame(width: 120, height: 16)`.

> A light passes over it, and stands still while the system asks for less motion.
Üstünden açık bir bant geçer; sistem hareketin azaltılmasını istediği sürece bant durur.

### accessibilityLabel

> What a screen reader says for it: "loading" in its language unless given. Of several blocks of one thing let one speak, and hide the others with SwiftUI's `.accessibilityHidden(true)`.
Ekran okuyucunun onun için söylediği: verilmezse kendi dilinde "yükleniyor". Tek bir şeyin birkaç bloğu varsa yalnızca biri konuşsun, ötekileri SwiftUI'ın `.accessibilityHidden(true)`'suyla gizle.

### colors

> The block's own colours, in place of the ones around.
Bloğun kendi renkleri, çevredekilerin yerine.

### shape

> The block's shape: the theme's `xs` unless given.
Bloğun şekli: verilmezse temanın `xs`'i.

### tagKey

> The skeleton's automation key: it is `Skeleton_<tagKey>`. Without one it has no tag.
İskeletin otomasyon anahtarı: iskelet `Skeleton_<tagKey>` adını alır. Anahtar verilmezse etiketi yoktur.

## PantrixSkeletonText

> Lines of a text that is still loading, the last one shorter, as a paragraph ends.
Yüklenmesi süren bir metnin satırları; sonuncusu, bir paragrafın bitişi gibi, daha kısadır.

### accessibilityLabel

> What a screen reader says for them all, once: "loading" in its language unless given.
Ekran okuyucunun hepsi için bir kez söylediği: verilmezse kendi dilinde "yükleniyor".

### colors

> The lines' own colours, in place of the ones around.
Satırların kendi renkleri, çevredekilerin yerine.

### lineHeight

> How tall each is: the spacing scale's `md` unless given.
Her satırın yüksekliği: verilmezse boşluk ölçeğinin `md`'si.

### lines

> How many lines there are.
Kaç satır olduğu.

### tagKey

> The lines' automation key: they are `SkeletonText_<tagKey>`. Without one they have no tag.
Satırların otomasyon anahtarı: satırlar `SkeletonText_<tagKey>` adını alır. Anahtar verilmezse etiketleri yoktur.

## PantrixSkeletonColors

> What a skeleton is drawn in: a colour that is set is used, and one that is left out is the one of the screen around, or the theme's.
Bir iskeletin çizildiği renkler: verilen renk kullanılır, verilmeyen çevredeki ekranınki ya da temanınkidir.

> Colours that set what they are given of `base` and `highlight`.
`base` ve `highlight`'tan verilenleri belirleyen renkler.

### base

> The block itself: the theme's `disabledContent`.
Bloğun kendisi: temanın `disabledContent` rengi.

### highlight

> The light that passes over it: the theme's `divider`.
Üstünden geçen açık bant: temanın `divider` rengi.
