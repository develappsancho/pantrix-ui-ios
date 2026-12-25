## PantrixOverlayWindow

> The window an overlay opened here is shown over, as an overlay that keeps off a fold places itself by: where that window is, its folds, and where the overlay was opened from.
Burada açılan bir katmanın üstünde gösterildiği pencere, kat yerinden uzak duran bir katmanın kendini yerleştirdiği bilgiyle: o pencerenin nerede olduğu, kat yerleri ve katmanın nereden açıldığı.

> It is the window the app is in, or the `PantrixWindowFrame` the content is drawn in. An overlay opened inside a frame takes the frame for its window, as a dialog opened in a preview of a foldable opens in that preview: its scrim covers the frame, a sheet comes in from the frame's edges and a fold is the frame's. The room a scaffold tells one of its panes as its window is not such a window: a dialog opened in a pane is shown over the window the pane is in.
Bu, uygulamanın içinde olduğu pencere ya da içeriğin çizildiği `PantrixWindowFrame`'dir. Bir çerçevenin içinde açılan katman çerçeveyi kendi penceresi sayar; katlanan bir cihazın önizlemesinde açılan bir dialog'un o önizlemede açılması gibi: scrim'i çerçeveyi örter, sheet çerçevenin kenarlarından gelir, kat yeri çerçevenin kat yeridir. Bir scaffold'un panellerinden birine pencere olarak söylediği yer böyle bir pencere değildir: bir panelde açılan dialog, panelin içinde olduğu pencerenin üstünde gösterilir.

> Pantrix's own overlays place themselves by it, and an overlay of an app's own can as well:
Pantrix'in kendi katmanları buna göre yerleşir; uygulamanın kendi katmanı da yerleşebilir:

> Its places are in the coordinates of the window the app is in, which is SwiftUI's `global` space.
Yerleri, uygulamanın içinde olduğu pencerenin koordinatlarındadır; bu, SwiftUI'ın `global` uzayıdır.

### window

> The window the overlay is shown over, as what the overlay shows is to be told of it: the frame's, and otherwise the one the outermost `PantrixTheme` stands for. Not the room of a pane the overlay was opened in.
Katmanın üstünde gösterildiği pencere, katmanın gösterdiklerine söyleneceği hâliyle: çerçeveninki, yoksa en dıştaki `PantrixTheme`'in temsil ettiği pencere. Katmanın açıldığı bir panelin yeri değildir.

### frame

> Where the frame is seen, in the window the app is in, cut to what of it is in view: a frame partly scrolled out of its page is the part still seen, and an overlay over it covers no more. Nil over the window the app is in, which an overlay covers whole, and until the frame has been placed.
Çerçevenin, uygulamanın içinde olduğu pencerede görüldüğü yer, görünen kısmına kesilmiş: sayfasında kısmen kayıp gitmiş bir çerçeve hâlâ görünen kısmıdır ve üstündeki katman daha fazlasını örtmez. Uygulamanın içinde olduğu pencerenin üstünde nil'dir, bir katman onu bütünüyle örter; çerçeve yerleşene kadar da nil'dir.

### scale

> How large the frame is drawn: the share of its own size it is drawn at, less than 1 under a scale effect that draws it smaller. An overlay over it is drawn as much smaller, as what the frame holds is. It is 1 over the window the app is in.
Çerçevenin ne kadar büyük çizildiği: kendi boyutunun hangi payında çizildiği, onu küçülten bir ölçek etkisi altında 1'den az. Üstündeki katman da, çerçevenin içindekiler gibi, o kadar küçük çizilir. Uygulamanın içinde olduğu pencerenin üstünde 1'dir.

### folds

> The window's folds, where they are in the window the app is in, drawn as much smaller as a frame drawn smaller is. A frame that has not been placed has none yet.
Pencerenin kat yerleri, uygulamanın içinde olduğu pencerede durdukları yerde; küçük çizilen bir çerçeveninkiler o kadar küçük. Yerleşmemiş bir çerçevenin henüz kat yeri yoktur.

### openedFrom

> Where an overlay opened now is opened from, in the window the app is in: where the last press in the window landed. Nil before anything has been pressed.
Şimdi açılan bir katmanın, uygulamanın içinde olduğu pencerede nereden açıldığı: penceredeki son basışın düştüğü yer. Henüz hiçbir şeye basılmadıysa nil.

> It is asked once, as the overlay opens: a press inside the overlay is where the next one is opened from.
Katman açılırken bir kez sorulur: katmanın içindeki bir basış, bir sonrakinin açıldığı yerdir.

## EnvironmentValues.pantrixOverlayWindow

> The window an overlay opened here is shown over: the `PantrixWindowFrame` the content is drawn in, or the window the app is in.
Burada açılan bir katmanın üstünde gösterildiği pencere: içeriğin çizildiği `PantrixWindowFrame` ya da uygulamanın içinde olduğu pencere.

## View.keepClearOfFolds

> Keeps the view out from under a fold that hides what is drawn there: it stands on the larger side of the fold.
Görünümü, altına çizileni gizleyen bir kat yerinin altından uzak tutar: görünüm kat yerinin geniş yanında durur.
