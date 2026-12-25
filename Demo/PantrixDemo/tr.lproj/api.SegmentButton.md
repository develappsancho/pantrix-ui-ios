## PantrixSegmentButton

> A segment button: a small set of choices side by side in one control, one of them chosen.
Bir segment düğmesi: tek bir kontrolde yan yana duran birkaç seçenek, biri seçili.

> A choice changes what is on the screen around it at once: a list's order, a chart's span, a map's layer. A pill slides to it. A screen reader hears a group of buttons, one of them selected, and the arrow keys of a keyboard move the choice.
Bir seçim çevresindeki ekranı hemen değiştirir: bir listenin sırasını, bir grafiğin aralığını, bir haritanın katmanını. Bir hap seçilene kayar. Ekran okuyucu, biri seçili bir düğmeler grubu duyar; bir klavyenin ok tuşları seçimi taşır.

### accessibilityLabel

> What the choice is, for a screen reader: "Sort by".
Ekran okuyucu için, seçimin ne olduğu: "Sıralama".

### colors

> The control's own colours, in place of the theme's.
Kontrolün kendi renkleri, temanınkilerin yerine.

### fullWidth

> Whether the segments share the width the control is given evenly, or are as wide as their labels.
Segmentlerin kontrole verilen genişliği eşit mi paylaştığı, yoksa etiketleri kadar mı geniş olduğu.

### labelStyle

> The type the labels are set in: the style's role unless given.
Etiketlerin yazıldığı yazı stili: verilmezse stilin rolü.

### options

> The choices, in order. None draws nothing.
Seçenekler, sırasıyla. Hiç seçenek yoksa bir şey çizilmez.

### selected

> The value of the chosen segment. A value no option has chooses none, and no pill is drawn.
Seçili segmentin değeri. Hiçbir seçeneğin olmayan bir değer hiçbirini seçmez ve hap çizilmez.

### style

> This control's own changes to the theme's `PantrixSegmentButtonStyle`.
Bu kontrolün, temanın `PantrixSegmentButtonStyle`'ında yaptığı değişiklikler.

### tagKey

> The control's automation key: it is `SegmentButton_<tagKey>`, and its segments are named inside it.
Kontrolün otomasyon anahtarı: kontrol `SegmentButton_<tagKey>` adını alır, segmentleri de onun içinde adlandırılır.

> Makes a control that may have none of its segments chosen.
Segmentlerinden hiçbiri seçili olmayabilen bir kontrol oluşturur.

### selected

> The value of the chosen segment, or nil for none.
Seçili segmentin değeri ya da hiçbiri için nil.

## PantrixSegmentOption

> One choice of a `PantrixSegmentButton`.
Bir `PantrixSegmentButton`'ın bir seçeneği.

### enabled

> Whether the segment can be chosen.
Segmentin seçilip seçilemeyeceği.

### icon

> What is drawn before the label, or nil for nothing.
Etiketin önünde çizilen ya da hiçbir şey için nil.

### label

> The visible text, and the segment's name for a screen reader.
Görünen metin ve segmentin ekran okuyucudaki adı.

### tagKey

> The segment's automation key, or nil for its place in the control.
Segmentin otomasyon anahtarı ya da kontroldeki yeri için nil.

### value

> What the control's selection is once the segment is chosen.
Segment seçilince kontrolün seçiminin aldığı değer.

> Makes a choice with something of an app's own beside its label, drawn in the label's colour and type.
Etiketinin yanında uygulamanın kendi parçası olan bir seçenek oluşturur; parça etiketin renginde ve yazısında çizilir.

### icon

> What is drawn before the label where there is no `leading`, or nil for nothing.
`leading` yokken etiketin önünde çizilen ya da hiçbir şey için nil.

### leading

> What stands before the label in place of the icon, no larger than it: a coloured dot.
Etiketin önünde, ikonun yerinde duran ve ondan büyük olmayan: renkli bir nokta.

### trailing

> What follows the label: how many there are of what the segment shows.
Etiketin ardından gelen: segmentin gösterdiğinden kaç tane olduğu.

### icon

> What is drawn before the label, in the label's colour, or nil for none. A screen reader passes it by.
Etiketin önünde, onun renginde çizilen ya da hiçbiri için nil. Ekran okuyucu onu atlar.

### enabled

> Whether the segment can be chosen. The arrow keys pass by one that cannot.
Segmentin seçilip seçilemeyeceği. Ok tuşları seçilemeyeni atlar.

### tagKey

> The segment's automation key: the segment is `Segment_<tagKey>` inside the tag of its control.
Segmentin otomasyon anahtarı: segment, kontrolünün etiketinin içinde `Segment_<tagKey>` adını alır.

## PantrixSegmentButtonStyle

> `PantrixSegmentButton`'s geometry: the track, the pill that slides inside it, and the room each segment gives its label.
`PantrixSegmentButton`'ın geometrisi: iz, içinde kayan hap ve her segmentin etiketine verdiği yer.

> The pill has no shape of its own: it is the track's with each corner smaller by the room between them, so that the two curve round the same centres on every brand's shape scale.
Hapın kendi şekli yoktur: her köşesi aralarındaki boşluk kadar küçültülmüş hâliyle izin şeklidir; böylece ikisi her markanın şekil ölçeğinde aynı merkezlerin çevresinde kıvrılır.

> A style that sets what it is given of `shape`, `height`, `trackPadding`, `segmentPadding`, `iconGap`, `iconSize`, `borderWidth`, `segmentGap`, `pillShadow`, `labelRole` and `labelWeight`.
Şunlardan verilenleri belirleyen bir stil: `shape`, `height`, `trackPadding`, `segmentPadding`, `iconGap`, `iconSize`, `borderWidth`, `segmentGap`, `pillShadow`, `labelRole` ve `labelWeight`.

### shape

> The track's shape.
İzin şekli.

### height

> The track's height. A label set larger than it has room for makes the track taller.
İzin yüksekliği. İze sığmayacak kadar büyük yazılan bir etiket onu uzatır.

### trackPadding

> The room between the track's edge and the pill.
İzin kenarı ile hap arasındaki boşluk.

### segmentPadding

> The room on each side of a segment's label.
Bir segmentin etiketinin iki yanındaki boşluk.

### iconGap

> The room between a segment's icon and its label.
Bir segmentin ikonu ile etiketi arasındaki boşluk.

### iconSize

> The width and height of a segment's icon.
Bir segmentin ikonunun genişliği ve yüksekliği.

### borderWidth

> The width of the edge drawn inside the track: none on Pantrix's own.
İzin içine çizilen kenarın kalınlığı: Pantrix'in kendisinde yoktur.

### segmentGap

> The room between two segments: none on Pantrix's own.
İki segment arasındaki boşluk: Pantrix'in kendisinde yoktur.

### pillShadow

> The shadow under the pill: none on Pantrix's own.
Hapın altındaki gölge: Pantrix'in kendisinde yoktur.

### labelRole

> The role of the type scale the labels are set in: `label` unless given.
Etiketlerin yazıldığı yazı ölçeği rolü: verilmezse `label`.

### labelWeight

> The labels' weight: their role's own unless given.
Etiketlerin ağırlığı: verilmezse rollerinin kendi ağırlığı.

## PantrixSegmentButtonColors

> What a `PantrixSegmentButton` is painted with, for one that does not take the theme's: a colour that is set is used, and one that is left out stays the theme's role.
Temanın renklerini almayan bir `PantrixSegmentButton`'ın boyandığı renkler: verilen renk kullanılır, verilmeyen temanın rolünde kalır.

> Colours that set what they are given of `track`, `pill`, `selectedContent`, `unselectedContent` and `border`.
`track`, `pill`, `selectedContent`, `unselectedContent` ve `border`'dan verilenleri belirleyen renkler.

### track

> The track the segments stand on: the neutral role's `container`.
Segmentlerin üstünde durduğu iz: neutral rolünün `container` rengi.

### pill

> The pill under the chosen segment: the theme's `surface`.
Seçili segmentin altındaki hap: temanın `surface` rengi.

### selectedContent

> The label and the icon of the chosen segment: the theme's `primary`, or the colour that reads on a `pill` that is given.
Seçili segmentin etiketi ve ikonu: temanın `primary` rengi ya da verilen bir `pill`'in üstünde okunan renk.

### unselectedContent

> The label and the icon of the other segments: the theme's `textSecondary`, or the colour that reads on a `track` that is given.
Öteki segmentlerin etiketi ve ikonu: temanın `textSecondary` rengi ya da verilen bir `track`'in üstünde okunan renk.

### border

> The edge inside the track, where its style gives the edge a width: the theme's `border`.
Stili kenara bir kalınlık veriyorsa, izin içindeki kenar: temanın `border` rengi.
