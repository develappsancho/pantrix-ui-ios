## PantrixChip

> A chip: a short word in a pill that does something, stands for a value that can be taken away, or is a filter that is on or off.
Bir çip: hap biçiminde kısa bir söz; bir iş yapar, çıkarılabilen bir değeri gösterir ya da açık veya kapalı bir süzgeçtir.

> Makes a chip that does something when it is pressed, or stands for a value.
Basılınca bir iş yapan ya da bir değeri gösteren bir çip kurar.

### action

> What a press does, or nil for a value with nothing to press.
Bir basışın yaptığı; basılacak bir şeyi olmayan bir değer için nil.

### colors

> The chip's own colours, in place of the theme's.
Çipin kendi renkleri, temanınkilerin yerine.

### label

> What the chip says.
Çipin söylediği.

### leading

> What stands before the label in place of an icon: a face, a coloured dot.
Etiketin önünde, bir ikonun yerinde duran: bir yüz, renkli bir nokta.

### leadingIcon

> What stands before the label, or nil for nothing.
Etiketin önünde duran; hiçbir şey durmayacaksa nil.

### onRemove

> What the cross at the chip's end does, or nil for a chip without one.
Çipin sonundaki çarpının yaptığı; çarpısı olmayan bir çip için nil.

### style

> This chip's own changes to the theme's `PantrixChipStyle`.
Bu çipin, temanın `PantrixChipStyle`'ında yaptığı değişiklikler.

### tagKey

> The chip's automation key: the chip is `Chip_<tagKey>`, and its cross `ChipRemove_<tagKey>`.
Çipin otomasyon anahtarı: çip `Chip_<tagKey>`, çarpısı `ChipRemove_<tagKey>` olur.

### trailing

> What follows the label: a count.
Etiketin ardından gelen: bir sayı.

> Makes a filter: a chip that is on or off, with a tick before its label while it is on.
Bir süzgeç kurar: açık ya da kapalı olan, açıkken etiketinin önünde bir onay işareti taşıyan bir çip.

### leading

> What stands before the label, on and off alike, no larger than the style's icon.
Etiketin önünde, açıkken de kapalıyken de duran; stilin ikonundan büyük olmaz.

### leadingIcon

> What stands before the label while the filter is off, or nil for nothing.
Süzgeç kapalıyken etiketin önünde duran; hiçbir şey durmayacaksa nil.

### readOnly

> Whether it only shows what was chosen: it takes no press and no focus, and is not drawn as disabled.
Yalnızca seçileni gösterip göstermediği: basış ve odak almaz, devre dışı gibi de çizilmez.

### selected

> Whether the filter is on.
Süzgecin açık olup olmadığı.

### tagKey

> The chip's automation key: the chip is `Chip_<tagKey>`. Without one it has no tag.
Çipin otomasyon anahtarı: çip `Chip_<tagKey>` olur. Anahtar verilmezse etiketi olmaz.

### trailing

> What follows the label: how many there are of what the filter leaves.
Etiketin ardından gelen: süzgecin bıraktıklarından kaç tane olduğu.

## PantrixChoiceChip

> A chip that is one choice of several, of which one is chosen: a size, a time.
Birinin seçildiği birkaç seçenekten biri olan bir çip: bir beden, bir saat.

### action

> Chooses it. Pressing the choice again does nothing.
Onu seçer. Seçili olana yeniden basmak bir şey yapmaz.

### leading

> What stands before the label, no larger than the style's icon.
Etiketin önünde duran; stilin ikonundan büyük olmaz.

### selected

> Whether this is the choice.
Seçili olanın bu olup olmadığı.

### trailing

> What follows the label.
Etiketin ardından gelen.

## PantrixChipStyle

> `PantrixChip`'s geometry, and the type of what it says.
`PantrixChip`'in geometrisi ve söylediğinin yazısı.

> A style that sets what it is given of `shape`, `height`, `horizontalPadding`, `iconPadding`, `iconSize`, `borderWidth`, `labelRole`, `labelWeight`, `countRole`, `reservesTouchTarget` and `borderDash`.
Şunlardan verilenleri belirleyen bir stil: `shape`, `height`, `horizontalPadding`, `iconPadding`, `iconSize`, `borderWidth`, `labelRole`, `labelWeight`, `countRole`, `reservesTouchTarget` ve `borderDash`.

### shape

> The chip's shape: fully round unless a brand or a theme sets another.
Çipin şekli: bir marka ya da bir tema başkasını vermedikçe tam yuvarlak.

### height

> The least the chip is tall. A label set larger makes it taller.
Çipin en az yüksekliği. Daha büyük yazılan bir etiket onu yükseltir.

### horizontalPadding

> The room between the label and an end of the chip that has nothing beside the label.
Etiketle çipin, etiketin yanında hiçbir şey olmayan ucu arasındaki boşluk.

### iconPadding

> The room on each side of an icon and of the cross.
Bir ikonun ve çarpının her yanındaki boşluk.

### iconSize

> The width and height of the icon and of the cross.
İkonun ve çarpının genişliği ve yüksekliği.

### borderWidth

> How thick the chip's edge is.
Çipin kenarının ne kadar kalın olduğu.

### labelRole

> The role of the type scale the label is set in: `label` unless given.
Etiketin yazıldığı yazı ölçeği rolü: verilmezse `label`.

### labelWeight

> The label's weight: its role's own unless given.
Etiketin kalınlığı: verilmezse rolünün kendisininki.

### countRole

> The role what stands beside the label is set in, such as a count: the label's unless given.
Etiketin yanında duranın, bir sayı gibi, yazıldığı rol: verilmezse etiketinki.

### reservesTouchTarget

> Whether the chip keeps the room a finger needs round itself. Without it the chips of a dense row stand closer, and a press just past one still reaches it.
Çipin, bir parmağın istediği yeri kendi çevresinde ayırıp ayırmadığı. Ayırmazsa sık bir satırın çipleri birbirine daha yakın durur ve çipin hemen dışına gelen bir basış yine ona ulaşır.

### borderDash

> How the edge is broken into dashes, or nil for a solid one: a chip that offers to add something.
Kenarın kesiklere nasıl bölündüğü; düz bir kenar için nil: bir şey eklemeyi öneren bir çip.

## PantrixChipColors

> What a `PantrixChip` is painted with, for one that does not take the theme's: a colour that is set is used, and one that is left out stays the theme's role.
Temanınkileri almayan bir `PantrixChip`'in boyandığı renkler: verilen renk kullanılır, verilmeyen temanın rolünde kalır.

> Colours that set what they are given of `container`, `content`, `icon`, `border`, `selectedContainer`, `selectedContent` and `selectedBorder`.
Şunlardan kendilerine verilenleri ayarlayan renkler: `container`, `content`, `icon`, `border`, `selectedContainer`, `selectedContent` ve `selectedBorder`.

### container

> The fill: none unless given.
Dolgu: verilmezse yoktur.

### content

> The label's colour: the theme's `textPrimary`, or the colour that reads on a `container` that is given.
Etiketin rengi: temanın `textPrimary`'si, ya da verilen bir `container`'ın üstünde okunan renk.

### icon

> The icon's and the cross's colour: the theme's `textSecondary`, or the colour that reads on a `container` that is given.
İkonun ve çarpının rengi: temanın `textSecondary`'si, ya da verilen bir `container`'ın üstünde okunan renk.

### border

> The edge's colour: the theme's `border`.
Kenarın rengi: temanın `border`'ı.

### selectedContainer

> The fill of a chip that is on: the primary role's `container`.
Açık bir çipin dolgusu: primary rolünün `container`'ı.

### selectedContent

> The label's and the icon's colour on it: the primary role's `onContainer`, or the colour that reads on a `selectedContainer` that is given.
Etiketin ve ikonun onun üstündeki rengi: primary rolünün `onContainer`'ı, ya da verilen bir `selectedContainer`'ın üstünde okunan renk.

### selectedBorder

> The edge of a chip that is on: none unless given.
Açık bir çipin kenarı: verilmezse yoktur.
