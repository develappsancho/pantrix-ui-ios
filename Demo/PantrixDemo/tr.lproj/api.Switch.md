## PantrixSwitchButton

> A switch: a setting that is on or off and takes effect at once, and the label it is the switch of.
Bir anahtar: açık ya da kapalı olan ve hemen uygulanan bir ayar ve ait olduğu etiket.

> The track, the label and the supporting text are one target: a press anywhere on them turns the switch, and a screen reader hears one switch, named by its label. The thumb can be dragged too.
İz, etiket ve yardım metni tek bir hedeftir: herhangi birine basmak anahtarı çevirir, ekran okuyucu da adını etiketinden alan tek bir anahtar duyar. Başparmak sürüklenebilir de.

### accessibilityLabel

> What a screen reader calls the switch in place of its label, for one that has none.
Etiketi olmayan bir anahtar için, ekran okuyucunun ona etiketinin yerine verdiği ad.

### checked

> Whether the switch is on.
Anahtarın açık olup olmadığı.

### colors

> The switch's own colours, in place of the theme's. A disabled switch keeps the theme's.
Anahtarın kendi renkleri, temanınkilerin yerine. Devre dışı bir anahtar temanınkileri korur.

### controlPosition

> Where the track stands: before the label, or after it, as a settings screen has it.
İzin nerede durduğu: etiketten önce ya da bir ayarlar ekranındaki gibi ondan sonra.

### error

> Whether the value is wrong: the supporting text turns to the danger role.
Değerin yanlış olup olmadığı: yardım metni danger rolüne döner.

### label

> The text beside the track: part of the target, and the switch's name for a screen reader.
İzin yanındaki metin: hedefin bir parçası ve anahtarın ekran okuyucudaki adı.

### style

> This switch's own changes to the theme's `PantrixSwitchStyle`.
Bu anahtarın, temanın `PantrixSwitchStyle`'ında yaptığı değişiklikler.

### tagKey

> The switch's automation key: it is `SwitchButton_<tagKey>`. Without one it has no tag.
Anahtarın otomasyon anahtarı: anahtar `SwitchButton_<tagKey>` adını alır. Otomasyon anahtarı verilmezse etiketi yoktur.

> Makes a switch that is a form's field: its value, its error and its key are the field's.
Bir formun alanı olan bir anahtar oluşturur: değeri, hatası ve otomasyon anahtarı alanınkidir.

### colors

> The switch's own colours, in place of the theme's.
Anahtarın kendi renkleri, temanınkilerin yerine.

### controlPosition

> Where the track stands beside its label.
İzin etiketinin hangi yanında durduğu.

## PantrixSwitchStyle

> `PantrixSwitchButton`'s track and its thumb.
`PantrixSwitchButton`'ın izi ve başparmağı.

> The thumb has a size for each state, for a design whose thumb grows as it is turned on and while it is held. iOS's own never changes its size, and neither does Pantrix's here.
Başparmağın her durum için bir boyutu vardır: açılırken ve tutulurken başparmağı büyüyen bir tasarım için. iOS'unki boyutunu hiç değiştirmez, burada Pantrix'inki de.

> A style that sets what it is given of `trackWidth`, `trackHeight`, `thumbSizeOff`, `thumbSizeOn`, `thumbSizePressed`, `strokeWidth`, `thumbAlwaysLight` and `thumbShadow`.
Şunlardan verilenleri belirleyen bir stil: `trackWidth`, `trackHeight`, `thumbSizeOff`, `thumbSizeOn`, `thumbSizePressed`, `strokeWidth`, `thumbAlwaysLight` ve `thumbShadow`.

### trackWidth

> The track's width, its edge included.
Kenarı içinde, izin genişliği.

### trackHeight

> The track's height, its edge included. The track's ends are as round as it is tall.
Kenarı içinde, izin yüksekliği. İzin uçları yüksekliği kadar yuvarlaktır.

### thumbSizeOff

> The thumb's width and height while the switch is off.
Anahtar kapalıyken başparmağın genişliği ve yüksekliği.

### thumbSizeOn

> The thumb's width and height while the switch is on.
Anahtar açıkken başparmağın genişliği ve yüksekliği.

### thumbSizePressed

> The thumb's width and height while it is pressed or dragged.
Basılıyken ya da sürüklenirken başparmağın genişliği ve yüksekliği.

### strokeWidth

> How thick the edge of a track that is off is. Nought draws none.
Kapalı bir izin kenarının kalınlığı. Sıfırsa kenar çizilmez.

### thumbAlwaysLight

> Whether the thumb is white whatever the theme and the state, as iOS has it, and not in the colour paired with its track.
Başparmağın, izinin renginin eşi olan renkte değil, iOS'taki gibi tema ve durum ne olursa olsun beyaz olup olmadığı.

### thumbShadow

> How far the thumb stands above the track, which its shadow shows. Nought draws none.
Başparmağın izin ne kadar üstünde durduğu; bunu gölgesi gösterir. Sıfırsa gölge çizilmez.

### scaled

> Nothing here is air: the track, its thumb and its edge stay as they are.
Buradaki hiçbir şey boşluk değildir: iz, başparmağı ve kenarı olduğu gibi kalır.

## PantrixSwitchColors

> What a `PantrixSwitchButton` is painted with, for one that does not take the theme's: a colour that is set is used, and one that is left out stays the theme's role.
Temanın renklerini almayan bir `PantrixSwitchButton`'ın boyandığı renkler: verilen renk kullanılır, verilmeyen temanın rolünde kalır.

> Colours that set what they are given of `checkedTrack`, `checkedThumb`, `uncheckedTrack`, `uncheckedThumb` and `border`.
`checkedTrack`, `checkedThumb`, `uncheckedTrack`, `uncheckedThumb` ve `border`'dan verilenleri belirleyen renkler.

### checkedTrack

> The track's fill when the switch is on: the theme's `primary`.
Anahtar açıkken izin dolgusu: temanın `primary` rengi.

### checkedThumb

> The thumb when the switch is on: white where the style keeps it light, or else the colour that stands out on `checkedTrack`.
Anahtar açıkken başparmak: stil onu açık renkte tutuyorsa beyaz, tutmuyorsa `checkedTrack`'in üstünde seçilen renk.

### uncheckedTrack

> The track's fill when the switch is off: a tint of the theme's `borderStrong`.
Anahtar kapalıyken izin dolgusu: temanın `borderStrong` renginin soluk bir tonu.

### uncheckedThumb

> The thumb when the switch is off: white where the style keeps it light, or else the colour that stands out on `uncheckedTrack`.
Anahtar kapalıyken başparmak: stil onu açık renkte tutuyorsa beyaz, tutmuyorsa `uncheckedTrack`'in üstünde seçilen renk.

### border

> The edge of a track that is off, where the style draws one: the theme's `borderStrong`.
Stil bir kenar çiziyorsa, kapalı bir izin kenarı: temanın `borderStrong` rengi.

## PantrixControlPosition

> Where a checkbox's box, a radio button's ring or a switch's track stands beside its label.
Bir onay kutusunun kutusunun, bir radyo düğmesinin halkasının ya da bir anahtarın izinin, etiketinin hangi yanında durduğu.

### start

> Before the label, at the row's start.
Etiketten önce, satırın başında.

### end

> After the label, at the end of the width the row is given. The label and its help wrap in what the control leaves.
Etiketten sonra, satıra verilen genişliğin sonunda. Etiket ve yardım metni, kontrolden kalan yerde satırlara bölünür.
