## PantrixTabs

> A row of tabs that switches between views of the same content: one is selected, and a mark slides to the one that is selected next.
Aynı içeriğin görünümleri arasında geçen bir sekme satırı: biri seçilidir ve bir işaret, bir sonraki seçilene kayar.

> The arrows of a keyboard select the tab beside the one that has the focus, and Home and End the first and the last.
Bir klavyenin okları odağı alan sekmenin yanındakini, Home ve End ilk ve son sekmeyi seçer.

### colors

> The row's own colours, in place of the theme's.
Satırın kendi renkleri, temanınkilerin yerine.

### scrollable

> Whether each tab is as wide as its label, in a row that scrolls sideways and keeps the selected tab in view. Without it the tabs share the row's width.
Her sekmenin, yana kayan ve seçili sekmeyi görünür tutan bir satırda etiketi kadar geniş olup olmadığı. Verilmezse sekmeler satırın genişliğini paylaşır.

### selectedIndex

> The selected tab's place. Outside `tabs` none is selected.
Seçili sekmenin sırası. `tabs`'in dışındaysa hiçbiri seçili değildir.

### style

> This row's own changes to the theme's `PantrixTabsStyle`.
Bu satırın, temanın `PantrixTabsStyle`'ında yaptığı değişiklikler.

### tabs

> The tabs, in order.
Sekmeler, sırayla.

### tagKey

> The row's automation key: it is `Tabs_<tagKey>`, and its tabs are named inside it.
Satırın otomasyon anahtarı: satır `Tabs_<tagKey>` olur, sekmeleri onun içinde adlandırılır.

### trailing

> What stands right after the last tab: a button that opens a new one.
Son sekmenin hemen ardında duran: yeni bir sekme açan bir düğme.

## PantrixTabItem

> One tab of `PantrixTabs`: its label, an icon or a slot before it, a slot and a badge after it, and a key for automation.
`PantrixTabs`'in bir sekmesi: etiketi, önünde bir ikon ya da bir yuva, ardında bir yuva ve bir rozet, ve otomasyon için bir anahtar.

### badge

> A count or a dot after the label, or nil for none.
Etiketin ardında bir sayı ya da bir nokta; yoksa nil.

### enabled

> Whether the tab can be selected.
Sekmenin seçilip seçilemeyeceği.

### label

> The tab's text.
Sekmenin metni.

### leading

> What stands before the label in place of an icon, no larger than one: a status's dot, a person's face.
Bir ikonun yerinde, ondan büyük olmadan etiketin önünde duran: bir durumun noktası, bir kişinin yüzü.

### onClose

> Closes the tab, or nil for one that is not closed.
Sekmeyi kapatır; kapatılmayan bir sekme için nil.

### tagKey

> The tab's automation key.
Sekmenin otomasyon anahtarı.

### trailing

> What stands after the label, in its colour and its type: a word, a tag.
Etiketin ardında, onun renginde ve yazısıyla duran: bir söz, bir etiket.

### unsaved

> Whether the tab's document has changes that are not saved.
Sekmenin belgesinde kaydedilmemiş değişiklikler olup olmadığı.

### label

> The tab's text, and its name for a screen reader.
Sekmenin metni ve ekran okuyucu için adı.

### unsaved

> Whether the tab's document has changes that are not saved: a dot at the tab's end.
Sekmenin belgesinde kaydedilmemiş değişiklikler olup olmadığı: sekmenin sonunda bir nokta.

### tagKey

> The tab's automation key, the same in every language: it is `Tab_<tagKey>`, or `Tab_<index>` without one, inside the tag of a row that has a key.
Sekmenin otomasyon anahtarı, her dilde aynıdır: sekme `Tab_<tagKey>`, anahtar verilmezse `Tab_<index>` olur; anahtarı olan bir satırın etiketinin içindedir.

### onClose

> Closes the tab, as a document's: a cross at its end, and the Delete key while the tab has the keyboard's focus. Nil for a tab that is not closed.
Sekmeyi bir belgeninki gibi kapatır: sonunda bir çarpı, klavyenin odağı sekmedeyken de Delete tuşu. Kapatılmayan bir sekme için nil.

## PantrixItemBadge

> The count or the dot on an item of a navigation bar, a tab or a sidebar.
Bir navigation bar'ın, bir sekmenin ya da bir sidebar'ın öğesindeki sayı ya da nokta.

### accessibilityLabel

> What a screen reader says for the badge after the item's name, or nil to hide it from them.
Ekran okuyucunun, öğenin adından sonra rozet için söylediği; rozeti ondan gizlemek için nil.

### compact

> Whether a large number is written short.
Büyük bir sayının kısa yazılıp yazılmadığı.

### count

> The number the badge shows, or nil for a dot.
Rozetin gösterdiği sayı; bir nokta için nil.

### maxCount

> The largest number that is written out.
Tam yazılan en büyük sayı.

### accessibilityLabel

> What a screen reader says for the badge after the item's name: "3 unread". Nil hides it from them.
Ekran okuyucunun, öğenin adından sonra rozet için söylediği: "3 okunmamış". nil rozeti ondan gizler.

## PantrixTabIndicator

> How `PantrixTabs` marks the selected tab.
`PantrixTabs`'in seçili sekmeyi nasıl işaretlediği.

### underline

> A line along the selected tab's bottom edge, over the hairline under the row.
Seçili sekmenin alt kenarı boyunca, satırın altındaki ince çizginin üstünde bir çizgi.

### top

> The same line along the tab's top edge, for a row that stands below what it switches.
Aynı çizgi, sekmenin üst kenarı boyunca: değiştirdiğinin altında duran bir satır için.

### pill

> A pill in the primary role's `container` behind the selected tab. A row of pills draws no hairline.
Seçili sekmenin arkasında, birincil rolün `container`'ında bir hap. Hap satırı ince çizgi çizmez.

### none

> Nothing: the selected tab is marked by its colour alone.
Hiçbir şey: seçili sekmeyi yalnızca rengi işaretler.

## PantrixTabIndicatorWidth

> How wide a line under or over the selected tab is.
Seçili sekmenin altındaki ya da üstündeki çizginin ne kadar geniş olduğu.

### tab

> As wide as the tab.
Sekme kadar geniş.

### content

> As wide as what the tab holds: its icon, its label and its badge.
Sekmenin tuttuğu kadar geniş: ikonu, etiketi ve rozeti.

## PantrixTabsStyle

> `PantrixTabs`' geometry, and how it marks the selected tab.
`PantrixTabs`'in geometrisi ve seçili sekmeyi nasıl işaretlediği.

> A style that sets what it is given of `height`, `horizontalPadding`, `indicatorHeight`, `minTabWidth`, `edgePadding`, `iconSize`, `iconGap`, `indicator`, `indicatorPadding`, `dividerWidth`, `indicatorWidth`, `labelRole`, `labelWeight`, `selectedLabelWeight` and `gap`.
Şunlardan verilenleri belirleyen bir stil: `height`, `horizontalPadding`, `indicatorHeight`, `minTabWidth`, `edgePadding`, `iconSize`, `iconGap`, `indicator`, `indicatorPadding`, `dividerWidth`, `indicatorWidth`, `labelRole`, `labelWeight`, `selectedLabelWeight` ve `gap`.

### height

> The least a tab is tall, where a finger does not need more.
Bir sekmenin en az yüksekliği, bir parmağa daha fazlası gerekmediği yerde.

### horizontalPadding

> The room inside a tab, before its icon or label and after its label.
Sekmenin içinde, ikonundan ya da etiketinden önceki ve etiketinden sonraki boşluk.

### indicatorHeight

> How thick the line that marks a tab is.
Bir sekmeyi işaretleyen çizginin kalınlığı.

### minTabWidth

> The least a tab of a row that scrolls is wide.
Kayan bir satırın sekmesinin en az genişliği.

### edgePadding

> The room before the first tab of a row that scrolls and after the last.
Kayan bir satırın ilk sekmesinden önceki ve sonuncusundan sonraki boşluk.

### iconSize

> The size of a tab's icon.
Bir sekmenin ikonunun boyutu.

### iconGap

> The room between a tab's icon and its label, and between its label and its badge.
Bir sekmenin ikonu ile etiketi ve etiketi ile rozeti arasındaki boşluk.

### indicator

> What marks the selected tab.
Seçili sekmeyi işaretleyen.

### indicatorPadding

> The room between a pill and the edges of the tab it marks.
Bir hap ile işaretlediği sekmenin kenarları arasındaki boşluk.

### dividerWidth

> How thick the hairline under the row is. Nought draws none.
Satırın altındaki ince çizginin kalınlığı. Sıfır hiç çizmez.

### indicatorWidth

> How wide the line that marks a tab is: the tab's width unless given.
Bir sekmeyi işaretleyen çizginin ne kadar geniş olduğu: verilmezse sekmenin genişliği.

### labelRole

> The role of the type scale a tab's label is set in: `label` unless given.
Bir sekmenin etiketinin yazıldığı yazı ölçeği rolü: verilmezse `label`.

### labelWeight

> The weight of a label of a tab that is not selected: its role's own unless given.
Seçili olmayan bir sekmenin etiketinin ağırlığı: verilmezse rolünün kendi ağırlığı.

### selectedLabelWeight

> The weight of the selected tab's label: `labelWeight` unless given.
Seçili sekmenin etiketinin ağırlığı: verilmezse `labelWeight`.

### gap

> The room between two tabs: none unless given.
İki sekme arasındaki boşluk: verilmezse hiç.

## PantrixTabsColors

> What `PantrixTabs` is painted with, for a row that does not take the theme's colours: a colour that is set is used, and one that is left out stays the theme's.
Temanın renklerini almayan bir satır için `PantrixTabs`'in boyandığı renkler: verilen renk kullanılır, verilmeyen temanınki kalır.

> Colours that set what they are given of `selectedContent`, `unselectedContent`, `indicator` and `divider`.
`selectedContent`, `unselectedContent`, `indicator` ve `divider` renklerinden verilenleri belirleyen renkler.

### selectedContent

> The label and the icon of the selected tab: the theme's `primary`, and on a pill the primary role's `onContainer`.
Seçili sekmenin etiketi ve ikonu: temanın `primary`'si, bir hapın üstünde birincil rolün `onContainer`'ı.

### unselectedContent

> The label and the icon of the other tabs: the theme's `textSecondary`.
Öteki sekmelerin etiketi ve ikonu: temanın `textSecondary`'si.

### indicator

> What marks the selected tab: the theme's `primary`, and for a pill the primary role's `container`.
Seçili sekmeyi işaretleyen: temanın `primary`'si, bir hap için birincil rolün `container`'ı.

### divider

> The hairline under the row: the theme's `divider`, or on a fill a share of what is written there.
Satırın altındaki ince çizgi: temanın `divider`'ı ya da bir dolgunun üstünde orada yazılanın bir payı.
