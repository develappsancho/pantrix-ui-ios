## PantrixNavigationRail

> The column at the start of a medium window with the app's main destinations, in place of the bar along the bottom of a narrow one.
Orta genişlikte bir pencerenin başlangıç kenarında, uygulamanın ana hedeflerini tutan sütun; dar bir pencerenin alt kenarındaki bar'ın yerini alır.

### alignment

> Where the destinations stand in the room the header and the footer leave: at its top, or in its middle or at its bottom, nearer the hand that holds a tablet. Ones that do not fit scroll.
Hedeflerin, başlığın ve alt yuvanın bıraktığı yerin neresinde durduğu: üstünde, ortasında ya da altında, bir tableti tutan ele daha yakın. Sığmayan hedefler kayar.

### colors

> The rail's own colours, in place of the theme's.
Rayın kendi renkleri, temanınkilerin yerine.

### footer

> What stands at the rail's bottom, for what is not a destination: the app's settings, the person who is signed in.
Rayın dibinde duran, bir hedef olmayan şey için: uygulamanın ayarları, oturum açan kişi.

### header

> What stands over the destinations: a button that makes something new, a logo.
Hedeflerin üstünde duran: yeni bir şey oluşturan bir düğme, bir logo.

### labels

> Which destinations write their name under their icon: every one unless told. A name that is not written is in a tooltip.
Hangi hedeflerin adını ikonunun altına yazdığı: başkası söylenmedikçe hepsi. Yazılmayan bir ad tooltip'te görünür.

### style

> This rail's own changes to the theme's `PantrixNavigationRailStyle`.
Bu rayın, temanın `PantrixNavigationRailStyle`'ında yaptığı değişiklikler.

### tagKey

> The rail's automation key: it is `NavigationRail_<tagKey>`, and its destinations `Item_<key>` inside it.
Rayın otomasyon anahtarı: ray `NavigationRail_<tagKey>`, içindeki hedefler `Item_<key>` olur.

> Makes a rail one of whose destinations is always shown.
Hedeflerinden birinde her zaman bulunulan bir ray oluşturur.

### footer

> What stands at the rail's bottom.
Rayın dibinde duran.

### header

> What stands over the destinations.
Hedeflerin üstünde duran.

## PantrixNavigationRailStyle

> `PantrixNavigationRail`'s geometry, and how it marks the destination that is shown.
`PantrixNavigationRail`'in geometrisi ve bulunulan hedefi nasıl işaretlediği.

> A style that sets what it is given of `width`, `indicatorWidth`, `indicatorHeight`, `iconSize`, `labelGap`, `itemMinHeight`, `itemSpacing`, `headerGap`, `verticalPadding`, `indicator`, `divider`, `indicatorShape` and `indicatorHoldsLabel`.
Şunlardan verilenleri belirleyen bir stil: `width`, `indicatorWidth`, `indicatorHeight`, `iconSize`, `labelGap`, `itemMinHeight`, `itemSpacing`, `headerGap`, `verticalPadding`, `indicator`, `divider`, `indicatorShape` ve `indicatorHoldsLabel`.

### width

> How wide the rail is.
Rayın genişliği.

### indicatorWidth

> How wide the pill behind an icon is, and the least it is wide where it goes round the label too.
Bir ikonun arkasındaki hapın genişliği; hap etiketi de sarıyorsa en az genişliği.

### indicatorHeight

> How tall the pill is, and the least it is tall where it goes round the label too.
Hapın yüksekliği; hap etiketi de sarıyorsa en az yüksekliği.

### itemMinHeight

> The least a destination is tall.
Bir hedefin en az yüksekliği.

### itemSpacing

> The room between two destinations.
İki hedefin arasındaki boşluk.

### headerGap

> The room between the header and the first destination.
Başlıkla ilk hedefin arasındaki boşluk.

### verticalPadding

> The room above what the rail holds and below it.
Rayın içindekilerin üstündeki ve altındaki boşluk.

### divider

> Whether a hairline parts the rail from what is beside it.
Rayı yanındakinden ince bir çizginin ayırıp ayırmadığı.

### indicatorShape

> The pill's shape: fully round unless given.
Hapın şekli: verilmezse tam yuvarlak.

### indicatorHoldsLabel

> Whether the pill goes round the icon and the label, and not behind the icon alone. The label is then drawn in the colour of the icon on the pill.
Hapın yalnız ikonun arkasında durmayıp ikonu ve etiketi sarıp sarmadığı. O zaman etiket, hapın üstündeki ikonun rengiyle yazılır.
