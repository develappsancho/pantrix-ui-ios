## PantrixSupportingPaneScaffold

> A screen's main content and a pane that supports it: a document and its comments, a chart and its filters. Side by side where the room has space for both; over the main content, or in its place, where it has not.
Bir ekranın ana içeriği ve onu destekleyen bir panel: bir belge ve yorumları, bir grafik ve filtreleri. İkisine de yer varsa yan yana; yoksa panel ana içeriğin üstünde ya da onun yerinde.

### main

> The screen's main content.
Ekranın ana içeriği.

### mainTitle

> What a screen reader calls the main content.
Ekran okuyucunun ana içeriği andığı ad.

### presentation

> How the supporting pane is shown where there is no room beside the main content.
Ana içeriğin yanında yer yokken destek panelinin nasıl gösterildiği.

### resizable

> Whether a handle between the two makes the supporting pane wider and narrower.
İkisinin arasında, destek panelini genişletip daraltan bir tutamaç olup olmadığı.

### state

> Whether the supporting pane is shown, and its width.
Destek panelinin gösterilip gösterilmediği ve genişliği.

### style

> This scaffold's own changes to the theme's `PantrixSupportingPaneScaffoldStyle`.
Bu scaffold'un, temanın `PantrixSupportingPaneScaffoldStyle`'ında yaptığı değişiklikler.

### supporting

> What supports it. It goes from beside the main content into a sheet and back as the window changes, and what it remembers by itself stays behind: keep a text that is typed in it with the screen.
Ana içeriği destekleyen. Pencere değiştikçe ana içeriğin yanından bir sheet'e geçer ve geri döner; kendi hatırladıkları geride kalır: içinde yazılan bir metni ekranla birlikte tut.

### supportingTitle

> What a screen reader calls the supporting pane, which is the title of the sheet it is shown in as well.
Ekran okuyucunun destek panelini andığı ad; panelin gösterildiği sheet'in başlığı da budur.

### tagKey

> The automation key: the scaffold is `SupportingPaneScaffold_<tagKey>`, its panes `SupportingPaneMain_…` and `SupportingPaneSupporting_…`, its handle `SupportingPaneHandle_…`, and its sheet's scrim and close button `SupportingPaneScrim_…` and `SupportingPaneClose_…`.
Otomasyon anahtarı: scaffold `SupportingPaneScaffold_<tagKey>`, panelleri `SupportingPaneMain_…` ve `SupportingPaneSupporting_…`, tutamacı `SupportingPaneHandle_…`, sheet'inin scrim'i ve kapatma düğmesi `SupportingPaneScrim_…` ve `SupportingPaneClose_…` olur.

## PantrixSupportingPaneState

> What a `PantrixSupportingPaneScaffold` shows: whether its supporting pane stands beside the main content, whether it is open over the main content where there is no room beside it, and how wide it was dragged.
Bir `PantrixSupportingPaneScaffold`'un ne gösterdiği: destek panelinin ana içeriğin yanında durup durmadığı, yanında yer yokken ana içeriğin üstünde açık olup olmadığı ve ne kadar geniş sürüklendiği.

### initiallyShownBeside

> Whether the supporting pane stands beside the main content at first, where there is room for both.
İkisine de yer varken destek panelinin başta ana içeriğin yanında durup durmadığı.

### isShownBeside

> Whether the supporting pane stands beside the main content where the room has space for both.
İkisine de yer varken destek panelinin ana içeriğin yanında durup durmadığı.

### isOpenOver

> Whether the supporting pane is open where there is no room beside the main content.
Ana içeriğin yanında yer yokken destek panelinin açık olup olmadığı.

### supportingWidth

> How wide the supporting pane was made by its handle, or nil while it is as wide as the scaffold's style says.
Destek panelinin tutamacıyla ne kadar genişletildiği; scaffold'un stilinin söylediği genişlikteyken nil.

### isShown

> Whether the supporting pane is in view as the scaffold's room stands: beside the main content, or over it.
Scaffold'un o anki yerinde destek panelinin görünüp görünmediği: ana içeriğin yanında ya da üstünde.

### show

> Shows the supporting pane: beside the main content where there is room, over it where there is not. Called before the scaffold has laid out its room, it shows the pane wherever the room puts it.
Destek panelini gösterir: yer varsa ana içeriğin yanında, yoksa üstünde. Scaffold yerini ölçmeden çağrılırsa paneli, yer onu nereye koyarsa orada gösterir.

### hide

> Hides the supporting pane, wherever it is.
Destek panelini, nerede olursa olsun gizler.

## PantrixSupportingPaneScope

> What each pane of a `PantrixSupportingPaneScaffold` is told of the scaffold it is in.
Bir `PantrixSupportingPaneScaffold`'un her paneline, içinde bulunduğu scaffold hakkında söylenenler.

### state

> The scaffold's state: what a pane shows and hides the supporting pane with.
Scaffold'un durumu: bir panel destek panelini onunla gösterir ve gizler.

### supportingPlace

> Where the supporting pane is as the room stands.
Destek panelinin o anki yerde nerede olduğu.

### isSupportingShown

> Whether the supporting pane is in view where it is: what a button that shows and hides it says.
Destek panelinin bulunduğu yerde görünüp görünmediği: onu gösterip gizleyen bir düğmenin söylediği.

## PantrixSupportingPanePlace

> Where a `PantrixSupportingPaneScaffold`'s supporting pane is, as the scaffold's room stands.
Bir `PantrixSupportingPaneScaffold`'un destek panelinin, scaffold'un o anki yerinde nerede olduğu.

### beside

> Beside the main content, or under it at the fold of a folding iPhone laid on a table.
Ana içeriğin yanında; masaya konmuş katlanan bir iPhone'un kat yerinde ise altında.

### sheet

> Over the main content, in the scaffold's sheet under its title and close button: it draws no header itself.
Ana içeriğin üstünde, scaffold'un sheet'inde, onun başlığının ve kapatma düğmesinin altında: panel kendisi başlık çizmez.

### inPlaceOfMain

> In the main content's place: its own bar has a back button that calls the state's `hide`.
Ana içeriğin yerinde: panelin kendi bar'ında, durumun `hide`'ını çağıran bir geri düğmesi vardır.

## PantrixSupportingPanePresentation

> How a `PantrixSupportingPaneScaffold` shows its supporting pane where there is no room beside the main content.
Ana içeriğin yanında yer yokken bir `PantrixSupportingPaneScaffold`'un destek panelini nasıl gösterdiği.

### sheet

> In a sheet over the main content, under the supporting pane's title: from the bottom in a room as narrow as a phone, and from the pane's side in a wider one.
Ana içeriğin üstünde bir sheet'te, destek panelinin başlığının altında: bir telefon kadar dar bir yerde alttan, daha geniş bir yerde panelin kendi yanından gelir.

### pane

> In the main content's place, sliding in over it: the supporting pane's own bar has a back button then.
Ana içeriğin yerinde, üstüne kayarak gelir: o zaman destek panelinin kendi bar'ında bir geri düğmesi vardır.

## PantrixSupportingPaneScaffoldStyle

> `PantrixSupportingPaneScaffold`'s geometry: how wide the supporting pane is beside the main content, how narrow a drag of the handle may make either, and the handle itself.
`PantrixSupportingPaneScaffold`'un geometrisi: destek panelinin ana içeriğin yanında ne kadar geniş olduğu, tutamacı sürüklemenin ikisini de ne kadar daraltabileceği ve tutamacın kendisi.

> A style that sets what it is given of `supportingWidth`, `minSupportingWidth`, `minMainWidth`, `gap`, `handleWidth`, `handleHeight`, `handleTarget`, `side` and `besideFrom`.
Şunlardan verilenleri belirleyen bir stil: `supportingWidth`, `minSupportingWidth`, `minMainWidth`, `gap`, `handleWidth`, `handleHeight`, `handleTarget`, `side` ve `besideFrom`.

### supportingWidth

> How wide the supporting pane is beside the main content until its handle is dragged, and the side sheet it is shown in where there is no room beside.
Tutamacı sürüklenene kadar destek panelinin ana içeriğin yanında ne kadar geniş olduğu; yanında yer yokken gösterildiği yan sheet'in genişliği de budur.

### minSupportingWidth

> The narrowest a drag of the handle makes the supporting pane.
Tutamacı sürüklemenin destek panelini en çok ne kadar daralttığı.

### minMainWidth

> The narrowest the main content is let be beside the supporting pane. A room that is too narrow for both at their narrowest shows the supporting pane over the main content.
Ana içeriğin destek panelinin yanında en çok ne kadar daralabildiği. İkisinin en dar hâline bile dar gelen bir yer, destek panelini ana içeriğin üstünde gösterir.

### side

> Which side of the main content the supporting pane stands at: the end unless told.
Destek panelinin ana içeriğin hangi yanında durduğu; söylenmezse sonunda.

### besideFrom

> The narrowest room the supporting pane stands beside the main content in: an expanded one unless told.
Destek panelinin ana içeriğin yanında durduğu en dar yer; söylenmezse geniş sınıfındaki bir yer.

## PantrixSupportingPaneSide

> Which side of the main content a `PantrixSupportingPaneScaffold`'s supporting pane stands at.
Bir `PantrixSupportingPaneScaffold`'un destek panelinin ana içeriğin hangi yanında durduğu.

### start

> Before the main content, where a line of text starts.
Ana içerikten önce, bir satırın başladığı yanda.

### end

> After the main content.
Ana içerikten sonra.
