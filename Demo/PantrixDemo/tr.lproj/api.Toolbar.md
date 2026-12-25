## PantrixToolbar

> A row of what a screen or a part of it can do: buttons with words, buttons with an icon, buttons that open a menu, and lines between their groups. What has no room goes into a menu behind a "…" at its end.
Bir ekranın ya da bir bölümünün yapabildikleri bir satırda: sözcüklü düğmeler, simge düğmeleri, menü açan düğmeler ve gruplarının arasında çizgiler. Yeri olmayan, sonundaki "…" düğmesinin menüsüne gider.

> The arrows of a keyboard go from one of its buttons to the next, and Home and End to the first and the last.
Bir klavyenin okları düğmelerinin birinden sonrakine, Home ve End ilkine ve sonuncusuna gider.

### accessibilityLabel

> What a screen reader calls the bar, or nil for one it hears only the buttons of.
Ekran okuyucunun bar'a verdiği ad; yalnızca düğmelerini duyduğu bir bar için nil.

### buttonSize

> How large the bar's buttons are.
Bar'ın düğmelerinin boyu.

### end

> The items at the bar's end, before the "…".
Bar'ın sonundaki, "…" düğmesinden önceki öğeler.

### menuItems

> The rows the "…" holds whatever the room, under the items that had none.
"…" menüsünün yer ne olursa olsun tuttuğu satırlar, yeri olmayan öğelerin altında.

### start

> The items at the bar's start.
Bar'ın başındaki öğeler.

### style

> This bar's own changes to the theme's `PantrixToolbarStyle`.
Bu bar'ın, temanın `PantrixToolbarStyle`'ında yaptığı değişiklikler.

### tagKey

> The bar's automation key: it is `Toolbar_<tagKey>`, its items `Action_<key>` inside it, in the bar and in the menu alike, and its "…" `More_actions`.
Bar'ın otomasyon anahtarı: bar `Toolbar_<tagKey>`, onun içinde öğeleri bar'da da menüde de `Action_<key>`, "…" düğmesi `More_actions` olur.

## PantrixToolbarItem

> One thing a `PantrixToolbar` holds: a button with words, a button with an icon alone, a button that opens a menu, or a line between two groups.
Bir `PantrixToolbar`'ın tuttuğu bir şey: sözcüklü bir düğme, yalnızca simgeli bir düğme, menü açan bir düğme ya da iki grubun arasındaki bir çizgi.

> Each has a key, the same in every language and one to a bar, and a priority. Where the bar is too narrow for all of them the ones of the lowest priority give way first: a button with an icon leaves its words out, and then goes into the bar's menu.
Her birinin, her dilde aynı ve bir bar'da bir tane olan bir anahtarı ve bir önceliği vardır. Bar hepsine dar geldiğinde önce en düşük öncelikliler yer açar: simgesi olan bir düğme sözcüklerini bırakır, sonra da bar'ın menüsüne gider.

### button

> A button with words, and an icon before them where it has one: the icon alone, its words for a tooltip and a screen reader, where the bar has no room for the words.
Sözcüklü bir düğme, varsa sözcüklerin önünde bir simgeyle: bar'da sözcüklere yer olmayınca yalnızca simge, sözcükleri ipucu ve ekran okuyucu için.

### button accessibilityLabel

> What a screen reader calls the button, where its words alone do not say what it does.
Sözcükleri tek başına ne yaptığını söylemediği yerde, ekran okuyucunun düğmeye verdiği ad.

### button action

> What a press does, in the bar or in the menu.
Bar'da ya da menüde bir basışın yaptığı.

### button enabled

> Whether the button can be pressed now.
Düğmeye şimdi basılıp basılamayacağı.

### button icon

> What stands before the words, and for the button where they have no room. A button without one goes into the menu then.
Sözcüklerin önünde, onlara yer olmayınca da düğmenin yerine duran. Simgesi olmayan bir düğme o zaman menüye gider.

### button key

> What names the item in the bar and in the menu.
Öğeyi bar'da ve menüde adlandıran.

### button label

> What the button does.
Düğmenin yaptığı.

### button priority

> How long the item stays in the bar as the room runs short.
Yer daraldıkça öğenin bar'da ne kadar kaldığı.

### button selected

> Whether the button is the one in effect among buttons that each show one view.
Her biri bir görünümü gösteren düğmeler arasında, düğmenin geçerli olan olup olmadığı.

### button tagKey

> The item's automation key, where it is not `key`: it is `Action_<tagKey>` in the bar and in the menu.
Öğenin otomasyon anahtarı, `key`'den başkaysa: öğe bar'da da menüde de `Action_<tagKey>` olur.

### button variant

> How the button is drawn in the bar. In the menu a destructive one has the menu's destructive colour.
Düğmenin bar'da nasıl çizildiği. Geri alınamayan bir işin düğmesi menüde, menünün silme rengindedir.

### iconButton

> A button with an icon alone, its label for a tooltip and a screen reader, and the row's words in the menu.
Yalnızca simgeli bir düğme; etiketi ipucu ve ekran okuyucu için, menüde de satırın sözcükleridir.

### iconButton icon

> What stands for what the button does.
Düğmenin yaptığının yerine duran.

### iconButton label

> What the button does, in a word or two.
Düğmenin yaptığı, bir iki sözcükle.

### iconButton tagKey

> The item's automation key, where it is not `key`.
Öğenin otomasyon anahtarı, `key`'den başkaysa.

### menu

> A button that opens a menu: a choice among several, as a document's format, with a chevron after its words. In the bar's own menu it is one row, which shows its items in the menu's place.
Menü açan bir düğme: birkaçı arasından bir seçim, bir belgenin biçimi gibi; sözcüklerinden sonra bir ok başıyla. Bar'ın kendi menüsünde tek satırdır ve öğelerini menünün yerinde gösterir.

### menu accessibilityLabel

> What a screen reader calls the button: the choice in effect and what pressing changes.
Ekran okuyucunun düğmeye verdiği ad: geçerli seçim ve basmanın neyi değiştirdiği.

### menu icon

> What stands for the button where its words have no room.
Sözcüklerine yer olmayınca düğmenin yerine duran.

### menu items

> The rows of its menu.
Menüsünün satırları.

### menu label

> What the button says: the choice in effect, or what the menu is for.
Düğmenin söylediği: geçerli seçim ya da menünün ne için olduğu.

### menu variant

> How the button is drawn in the bar.
Düğmenin bar'da nasıl çizildiği.

### divider

> A line between two groups of a bar. It is drawn only where something stands on either side of it.
Bir bar'ın iki grubunun arasındaki çizgi. Yalnızca iki yanında bir şey durduğunda çizilir.

### divider key

> What names the line.
Çizgiyi adlandıran.

## PantrixToolbarMenuItem

> A row of a menu a `PantrixToolbar` opens: of one of its buttons, or of the bar's own "…", which holds it whatever the room.
Bir `PantrixToolbar`'ın açtığı bir menünün satırı: düğmelerinden birinin menüsünün ya da bar'ın, onu yer ne olursa olsun tutan kendi "…" menüsünün.

### action

> What choosing the row does, once the menu has been closed.
Satırı seçmenin, menü kapandıktan sonra yaptığı.

### destructive

> Whether the row deletes, or undoes something that cannot be had back.
Satırın bir şeyi silip silmediği ya da geri alınamayacak bir şeyi bozup bozmadığı.

### enabled

> Whether the row can be chosen now.
Satırın şimdi seçilip seçilemeyeceği.

### icon

> What stands before the words, or nil for nothing.
Sözcüklerin önünde duran; bir şey yoksa nil.

### key

> What names the row.
Satırı adlandıran.

### label

> What the row does.
Satırın yaptığı.

### selected

> Whether the row is the choice in effect.
Satırın geçerli seçim olup olmadığı.

### tagKey

> The row's automation key, where it is not `key`.
Satırın otomasyon anahtarı, `key`'den başkaysa.

### key

> What names the row: the same in every language, one to a menu.
Satırı adlandıran: her dilde aynı, bir menüde bir tane.

### label

> What the row does, in a word or two.
Satırın yaptığı, bir iki sözcükle.

### selected

> Whether the row is the choice in effect among rows that each choose one thing.
Her biri bir şey seçen satırlar arasında, satırın geçerli seçim olup olmadığı.

### tagKey

> The row's automation key, where it is not `key`: it is `MenuItem_<tagKey>` inside the menu's tag.
Satırın otomasyon anahtarı, `key`'den başkaysa: satır menünün etiketinin içinde `MenuItem_<tagKey>` olur.

## PantrixToolbarStyle

> `PantrixToolbar`'s geometry: the room between two of its items, and how tall a line between two groups is.
`PantrixToolbar`'ın geometrisi: iki öğesinin arasındaki boşluk ve iki grubun arasındaki çizginin boyu.

> A style that sets what it is given of `gap` and `dividerHeight`.
Şunlardan verilenleri belirleyen bir stil: `gap` ve `dividerHeight`.

### gap

> The room between two items, and between the last item and the "…".
İki öğenin arasındaki ve son öğe ile "…" düğmesinin arasındaki boşluk.

### dividerHeight

> How tall a line between two groups is.
İki grubun arasındaki çizginin boyu.

## PantrixToolbarColors

> A `PantrixToolbar`'s own colours, where they are not the theme's. The bar has no fill of its own, and its buttons are drawn in their variants' colours.
Bir `PantrixToolbar`'ın, temanınkiler olmadığı yerde kendi renkleri. Bar'ın kendi dolgusu yoktur; düğmeleri varyantlarının renkleriyle çizilir.

> Colours that set `divider`.
`divider`'ı belirleyen renkler.

### divider

> The line between two groups: the theme's `divider`.
İki grubun arasındaki çizgi: temanın `divider`'ı.
