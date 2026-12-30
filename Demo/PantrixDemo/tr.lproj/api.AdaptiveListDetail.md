## PantrixListDetailScaffold

> A list and the detail of the item that is opened in it: side by side where the room has space for both, the detail in the list's place where it has not, and an extra pane beside the detail, or over it in a side sheet.
Bir liste ve içinde açılan öğenin ayrıntısı: ikisine de yer varsa yan yana, yoksa ayrıntı listenin yerinde; ayrıca ayrıntının yanında ya da üstünde, bir yan sheet'te ekstra bir panel.

> The scaffold counts its own room, not the window's: one pane in a compact or a medium one, two in an expanded one, and three from a large one on where there is an extra pane. The style's `besideFrom` starts the two in a narrower room, where the list and the detail both have their least widths. A fold that parts it from top to bottom makes them two at the least, and so does one that is opened flat, where both have those.
Scaffold pencerenin değil kendi yerini sayar: dar ya da orta bir yerde bir panel, geniş bir yerde iki, ekstra panel varsa büyük bir yerden itibaren üç. Stilin `besideFrom`'u ikiliyi daha dar bir yerde başlatır; liste ile ayrıntının ikisine de en az genişlikleri kalıyorsa. Yeri yukarıdan aşağı ayıran bir kat yeri panelleri en az iki yapar; düz açılmış olanı da, ikisine de bu genişlikler kalıyorsa.

### detail

> The detail of the item whose key it is given. A new key makes it anew.
Anahtarı verilen öğenin ayrıntısı. Yeni bir anahtar onu yeniden kurar.

### detailTitle

> What a screen reader calls the detail of an item, given the item's key.
Ekran okuyucunun, anahtarı verilen öğenin ayrıntısını andığı ad.

### emptyDetail

> What stands in the detail's place beside the list while no item is open.
Açık bir öğe yokken listenin yanında, ayrıntının yerinde duran.

### extra

> A third pane for the open item: the contact's history, a file's properties. It is shown once the state's `showExtra` is called.
Açık öğe için üçüncü bir panel: kişinin geçmişi, bir dosyanın özellikleri. Durumun `showExtra`'sı çağrılınca gösterilir.

### extraTitle

> What a screen reader calls the extra pane, which is the title of the side sheet it is shown in as well.
Ekran okuyucunun ekstra paneli andığı ad; panelin gösterildiği yan sheet'in başlığı da budur.

### list

> The list. It opens an item with the state's `select`.
Liste. Bir öğeyi durumun `select`'iyle açar.

### listTitle

> What a screen reader calls the list: "Inbox".
Ekran okuyucunun listeyi andığı ad: "Gelen kutusu".

### resizable

> Whether a handle between the list and the detail makes the list wider and narrower.
Liste ile ayrıntı arasında, listeyi genişletip daraltan bir tutamaç olup olmadığı.

### state

> What is open.
Neyin açık olduğu.

### style

> This scaffold's own changes to the theme's `PantrixListDetailScaffoldStyle`.
Bu scaffold'un, temanın `PantrixListDetailScaffoldStyle`'ında yaptığı değişiklikler.

### tagKey

> The automation key: the scaffold is `ListDetailScaffold_<tagKey>`, its panes `ListDetailList_…`, `ListDetailDetail_…` and `ListDetailExtra_…`, its handle `ListDetailHandle_…`, and its sheet's scrim and close button `ListDetailScrim_…` and `ListDetailClose_…`.
Otomasyon anahtarı: scaffold `ListDetailScaffold_<tagKey>`, panelleri `ListDetailList_…`, `ListDetailDetail_…` ve `ListDetailExtra_…`, tutamacı `ListDetailHandle_…`, sheet'inin scrim'i ve kapatma düğmesi `ListDetailScrim_…` ve `ListDetailClose_…` olur.

## PantrixListDetailState

> What a `PantrixListDetailScaffold` shows: which item of the list is open, whether its extra pane is shown, and how wide the list was dragged.
Bir `PantrixListDetailScaffold`'un ne gösterdiği: listenin hangi öğesinin açık olduğu, ekstra panelinin gösterilip gösterilmediği ve listenin ne kadar geniş sürüklendiği.

### initialSelectedKey

> The item that is open at first, or nil for none.
Başta açık olan öğe; hiçbiri için nil.

### selectedKey

> The key of the item that is open in the detail pane, or nil while none is.
Ayrıntı panelinde açık olan öğenin anahtarı; hiçbiri açık değilken nil.

### isExtraVisible

> Whether the extra pane is shown, the one beside the detail.
Ayrıntının yanındaki ekstra panelin gösterilip gösterilmediği.

### listWidth

> How wide the list was made by its handle, or nil while it is as wide as the scaffold's style says. An app that remembers a person's width sets it.
Listenin tutamacıyla ne kadar genişletildiği; scaffold'un stilinin söylediği genişlikteyken nil. Kullanıcının seçtiği genişliği hatırlayan bir uygulama onu verir.

### select

> Opens an item in the detail pane: in one pane at a time the detail takes the list's place.
Ayrıntı panelinde bir öğe açar: bir seferde tek panel gösterilirken ayrıntı listenin yerini alır.

### select key

> The item's key.
Öğenin anahtarı.

### back

> Goes back to the list: closes the detail and the extra pane, and no item is open.
Listeye döner: ayrıntıyı ve ekstra paneli kapatır, açık bir öğe kalmaz.

### showExtra

> Shows the extra pane: beside the detail where there is room for three panes, in a side sheet elsewhere.
Ekstra paneli gösterir: üç panele yer varsa ayrıntının yanında, yoksa bir yan sheet'te.

### hideExtra

> Hides the extra pane.
Ekstra paneli gizler.

## PantrixListDetailScope

> What each pane of a `PantrixListDetailScaffold` is told of the scaffold it is in.
Bir `PantrixListDetailScaffold`'un her paneline, içinde bulunduğu scaffold hakkında söylenenler.

### state

> The scaffold's state: what a pane opens an item, shows the extra pane and goes back with.
Scaffold'un durumu: bir panel bir öğeyi onunla açar, ekstra paneli onunla gösterir, onunla geri döner.

### paneCount

> How many panes the scaffold has room for side by side: one, two, or three where it was given an extra pane.
Scaffold'da yan yana kaç panele yer olduğu: bir, iki, ya da ekstra panel verilmişse üç.

### isSinglePane

> Whether the scaffold shows one pane at a time, the detail in the list's place: the detail's own bar shows a back button then.
Scaffold'un bir seferde tek panel gösterip göstermediği, ayrıntı listenin yerinde: o zaman ayrıntının kendi bar'ı bir geri düğmesi gösterir.

### isExtraInSheet

> Whether the extra pane is shown over the detail, in the scaffold's side sheet with a title and a close button of its own: an extra pane that draws its own header leaves it out then.
Ekstra panelin ayrıntının üstünde, scaffold'un kendi başlığı ve kapatma düğmesi olan yan sheet'inde gösterilip gösterilmediği: kendi başlığını çizen bir ekstra panel o zaman onu çizmez.

## PantrixListDetailScaffoldStyle

> `PantrixListDetailScaffold`'s geometry: how wide the list and the extra pane are beside the detail, how narrow a drag of the handle may make the list and the detail, and the handle itself.
`PantrixListDetailScaffold`'un geometrisi: listenin ve ekstra panelin ayrıntının yanında ne kadar geniş olduğu, tutamacı sürüklemenin listeyi ve ayrıntıyı ne kadar daraltabileceği ve tutamacın kendisi.

> A style that sets what it is given of `listWidth`, `minListWidth`, `minDetailWidth`, `extraWidth`, `gap`, `handleWidth`, `handleHeight`, `handleTarget` and `besideFrom`.
Şunlardan verilenleri belirleyen bir stil: `listWidth`, `minListWidth`, `minDetailWidth`, `extraWidth`, `gap`, `handleWidth`, `handleHeight`, `handleTarget` ve `besideFrom`.

### listWidth

> How wide the list is beside the detail until its handle is dragged.
Tutamacı sürüklenene kadar listenin ayrıntının yanında ne kadar geniş olduğu.

### minListWidth

> The narrowest a drag of the handle makes the list.
Tutamacı sürüklemenin listeyi en çok ne kadar daralttığı.

### minDetailWidth

> The narrowest the detail is let be beside the list.
Ayrıntının listenin yanında en çok ne kadar daralabildiği.

### extraWidth

> How wide the extra pane is beside the detail, where there is room for three panes.
Üç panele yer varken ekstra panelin ayrıntının yanında ne kadar geniş olduğu.

### handleWidth

> How thick the handle's bar is.
Tutamacın çubuğunun ne kadar kalın olduğu.

### handleHeight

> How long the handle's bar is.
Tutamacın çubuğunun ne kadar uzun olduğu.

### handleTarget

> How wide the strip is that a finger catches the handle by.
Bir parmağın tutamacı yakaladığı şeridin ne kadar geniş olduğu.

### besideFrom

> The narrowest room, by its width class, that the list and the detail stand side by side in where both have their least widths: `.expanded` unless given. `.medium` is for a tablet held upright. The extra pane stands beside them in a large room all the same.
İkisine de en az genişlikleri kalıyorsa liste ile ayrıntının yan yana durduğu en dar yer, genişlik sınıfıyla: verilmezse `.expanded`. `.medium`, dik tutulan bir tablet içindir. Ekstra panel onların yanında yine büyük bir yerde durur.
