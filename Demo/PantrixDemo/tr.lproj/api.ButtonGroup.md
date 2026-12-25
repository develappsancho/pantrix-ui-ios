## PantrixButtonGroup

> Actions that belong together: attached, as one control cut into buttons, or apart, evenly spaced.
Birbirine ait eylemler: bitişikken düğmelere bölünmüş tek bir kontrol, ayrıkken eşit aralıklı.

### attached

> Whether the buttons touch, with a line between them and one edge round them all, or stand apart.
Düğmelerin, aralarında bir çizgi ve hepsinin çevresinde tek bir kenarla birbirine değip değmediği; değmiyorsa ayrık dururlar.

### buttons

> The buttons, in order. None draws nothing.
Düğmeler, sırasıyla. Hiç düğme yoksa hiçbir şey çizilmez.

### colors

> The buttons' colours, in place of their variant's.
Düğmelerin renkleri, varyantlarınınkilerin yerine.

### equalWidth

> Whether the buttons share the width the group is given evenly.
Düğmelerin gruba verilen genişliği eşit paylaşıp paylaşmadığı.

### orientation

> Whether the buttons stand side by side or one under another.
Düğmelerin yan yana mı alt alta mı durduğu.

### shape

> The group's shape: its style's unless given.
Grubun şekli: verilmezse stilininki.

### size

> The buttons' height.
Düğmelerin yüksekliği.

### style

> This group's own changes to the theme's `PantrixButtonGroupStyle`.
Bu grubun, temanın `PantrixButtonGroupStyle`'ında yaptığı değişiklikler.

### tagKey

> The group's automation key: the group is `ButtonGroup_<tagKey>`, and its buttons are named inside it.
Grubun otomasyon anahtarı: grup `ButtonGroup_<tagKey>` olur ve düğmeleri onun içinde adlandırılır.

### variant

> How prominent the buttons are.
Düğmelerin ne kadar öne çıktığı.

## PantrixGroupButton

> One button of a `PantrixButtonGroup`: a label, with or without an icon before it, or an icon alone, which then has to be told what it does.
Bir `PantrixButtonGroup`'un tek bir düğmesi: önünde bir ikonla ya da ikonsuz bir etiket, ya da yalnızca bir ikon; o zaman ne yaptığının söylenmesi gerekir.

> Makes a button with a label.
Etiketli bir düğme kurar.

### accessibilityLabel

> What a screen reader says in place of the label, where the label does not say what the button does, as a "+" does not.
Ekran okuyucunun etiketin yerine söylediği; "+" gibi, etiketin düğmenin ne yaptığını söylemediği yerde.

### colors

> The button's own colours, in place of the group's and of its own variant's.
Düğmenin kendi renkleri, grubunkilerin ve kendi varyantınınkilerin yerine.

### enabled

> Whether the button can be pressed.
Düğmeye basılıp basılamayacağı.

### icon

> What stands before it, or nil for nothing.
Onun önünde duran; hiçbir şey durmayacaksa nil.

### loading

> Whether the button shows a spinner in place of its icon and takes no press.
Düğmenin ikonunun yerine bir spinner gösterip basış almadığı.

### tagKey

> The button's automation key, or nil for its place in the group.
Düğmenin otomasyon anahtarı; gruptaki sırasını kullanmak için nil.

### variant

> The button's own variant, in place of the group's.
Düğmenin kendi varyantı, grubunkinin yerine.

> Makes a button that is an icon alone.
Yalnızca bir ikon olan bir düğme kurar.

### accessibilityLabel

> What the button does, "More" and not what the icon looks like.
Düğmenin ne yaptığı: ikonun neye benzediği değil, "Daha fazla".

### icon

> The icon.
İkon.

### text

> The label, or nil for a button that is an icon alone.
Etiket; yalnızca bir ikon olan düğme için nil.

### icon

> What stands before the label, or the whole of a button without one.
Etiketin önünde duran, ya da etiketi olmayan bir düğmenin tamamı.

### accessibilityLabel

> What a screen reader says for the button: what an icon alone does, or what is read in place of a label that does not say what the button does.
Ekran okuyucunun düğme için söylediği: yalnızca bir ikonun ne yaptığı, ya da düğmenin ne yaptığını söylemeyen bir etiketin yerine okunan.

### loading

> Whether the button shows a spinner in place of its icon and takes no press, while what it began is under way.
Düğmenin, başlattığı iş sürerken ikonunun yerine bir spinner gösterip basış almadığı.

### variant

> The button's own variant, in place of the group's: the one action of a group that deletes.
Düğmenin kendi varyantı, grubunkinin yerine: bir grubun silen tek eylemi.

### tagKey

> The button's automation key: the button is `Button_<tagKey>` or `IconButton_<tagKey>` inside the tag of its group.
Düğmenin otomasyon anahtarı: düğme, grubunun etiketinin içinde `Button_<tagKey>` ya da `IconButton_<tagKey>` olur.

## PantrixButtonGroupStyle

> `PantrixButtonGroup`'s geometry.
`PantrixButtonGroup`'un geometrisi.

> A style that sets what it is given of `shape`, `dividerWidth` and `gap`.
Şunlardan verilenleri belirleyen bir stil: `shape`, `dividerWidth` ve `gap`.

### shape

> The group's shape while its buttons are attached, whose ends its first and its last button have, or each button's while they stand apart.
Düğmeleri bitişikken grubun şekli; uçlarını ilk ve son düğmesi taşır. Ayrıkken her düğmenin şekli.

### dividerWidth

> How thick the line between two attached buttons is.
Bitişik iki düğmenin arasındaki çizginin kalınlığı.

### gap

> The room between two buttons that stand apart.
Ayrık duran iki düğmenin arasındaki boşluk.
