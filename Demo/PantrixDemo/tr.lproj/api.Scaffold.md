## PantrixScaffold

> The frame of an app's screens: what is shown, with the bars around it and the snackbars over it.
Bir uygulamanın ekranlarının çerçevesi: gösterilen, çevresinde bar'lar, üstünde snackbar'lar.

> The bars are part of the content's safe area: a `ScrollView` or a `List` scrolls behind them and ends above them, and what does not scroll stands between them. Each bar's fill runs behind the status bar, the home indicator or whatever else is at its edge, and the keyboard comes over the bar at the bottom.
Bar'lar içeriğin güvenli alanının parçasıdır: bir `ScrollView` ya da `List` arkalarından kayar ve üstlerinde biter, kaymayan ise aralarında durur. Her bar'ın dolgusu durum çubuğunun, ana ekran göstergesinin ya da kenarında ne varsa onun arkasına uzanır; klavye alttaki bar'ın üstüne gelir.

> Given a `navigation` the scaffold decides where it stands: along the bottom of a window as narrow as a phone, along the leading edge of a wider one, and in the column a folding iPhone's outer screen keeps for bars. There the buttons of a `PantrixTopBar` in the scaffold go to that column as well.
`navigation` verilen scaffold onun nerede duracağına kendisi karar verir: telefon kadar dar bir pencerenin alt kenarında, daha genişinin başlangıç kenarında, katlanan bir iPhone'un dış ekranında ise sistemin bar'lar için ayırdığı sütunda. Orada scaffold'un içindeki bir `PantrixTopBar`'ın düğmeleri de o sütuna gider.

> Makes a scaffold whose bars stand where they are given.
Bar'ları verildikleri yerde duran bir scaffold kurar.

### bottomBar

> The bar at the bottom.
Alttaki bar.

### containerColor

> What the scaffold is filled with: the theme's `background` unless given.
Scaffold'un dolgusu: verilmezse temanın `background`'u.

### content

> The screen, between the bars.
Ekran, bar'ların arasında.

### contentColor

> The colour of what stands on it: the one the theme pairs with `containerColor` unless given.
Üstünde duranların rengi: verilmezse temanın `containerColor` ile eşleştirdiği.

### sideBar

> The bar along the leading edge: a `PantrixNavigationRail` or a `PantrixSidebar`.
Başlangıç kenarındaki bar: bir `PantrixNavigationRail` ya da bir `PantrixSidebar`.

### snackbarHost

> What shows the snackbars: a `PantrixSnackbarHost` of `snackbars` unless given.
Snackbar'ları gösteren: verilmezse `snackbars` için bir `PantrixSnackbarHost`.

### snackbars

> The snackbars shown over the content, which a screen inside reads as `pantrixSnackbars`.
İçeriğin üstünde gösterilen snackbar'lar; içerideki bir ekran onları `pantrixSnackbars` olarak okur.

### topBar

> The bar at the top: a `PantrixTopBar`.
Üstteki bar: bir `PantrixTopBar`.

> Makes a scaffold that stands the app's navigation where the window has room for it.
Uygulamanın gezinmesini pencerenin ona yeri olan yerine koyan bir scaffold kurar.

### navigation

> The app's destinations, drawn for where they stand.
Uygulamanın hedefleri, durdukları yere göre çizilmiş.

### style

> This scaffold's own changes to the theme's `PantrixScaffoldStyle`.
Bu scaffold'un, temanın `PantrixScaffoldStyle`'ında yaptığı değişiklikler.

## PantrixScaffoldNavigationPlacement

> Where a `PantrixScaffold` stands its navigation.
Bir `PantrixScaffold`'un gezinmesini koyduğu yer.

### bottom

> Along the bottom: a `PantrixNavigationBar`.
Alt kenarda: bir `PantrixNavigationBar`.

### start

> Along the leading edge: a `PantrixNavigationRail` or a `PantrixSidebar`.
Başlangıç kenarında: bir `PantrixNavigationRail` ya da bir `PantrixSidebar`.

### verticalBar

> In the column a folding iPhone's outer screen keeps for bars: a `PantrixNavigationBar` that runs upright.
Katlanan bir iPhone'un dış ekranının bar'lar için ayırdığı sütunda: dik duran bir `PantrixNavigationBar`.

## PantrixScaffoldStyle

> `PantrixScaffold`'s geometry.
`PantrixScaffold`'un geometrisi.

> A style that sets `sideNavigationMinWidth`, where it is given one.
Verilmişse `sideNavigationMinWidth`'i belirleyen bir stil.

### sideNavigationMinWidth

> From how wide a scaffold on its navigation stands along its leading edge.
Scaffold'un hangi genişliğinden itibaren gezinmenin başlangıç kenarında durduğu.

### scaled

> The style itself: the width navigation moves at is no air.
Stilin kendisi: gezinmenin yer değiştirdiği genişlik hava değildir.

## EnvironmentValues.pantrixSnackbars

> The snackbars of the layout around the view, or nil where nothing gives them: a `PantrixScaffold` that is given its `snackbars` does, so that a screen inside it shows one without the state being handed down to it.
Görünümün çevresindeki düzenin snackbar'ları; hiçbir şey vermiyorsa nil. `snackbars` verilen bir `PantrixScaffold` onları verir; böylece içindeki bir ekran, durum kendisine elden ele taşınmadan bir snackbar gösterir.
