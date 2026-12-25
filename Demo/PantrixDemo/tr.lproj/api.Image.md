## PantrixImage

> A picture in its own colours, scaled to the room it is given.
Kendi renklerinde bir resim, kendisine verilen yere göre ölçeklenmiş.

### accessibilityLabel

> What the picture shows, for a screen reader, or nil for one that is decoration, which hides it from them.
Resmin ne gösterdiği, ekran okuyucu için; süs olan bir resimde nil, bu da onu ekran okuyucudan gizler.

### alignment

> Where the picture stands in its room, or which part of it is seen where it fills it.
Resmin yerinin neresinde durduğu, ya da yerini doldurduğunda hangi parçasının göründüğü.

### alpha

> How much of what is under it the picture covers.
Resmin altındakinin ne kadarını örttüğü.

### contentMode

> Whether the whole picture is seen, or it fills its room and is cut at its edges: give one that fills its room both a width and a height.
Resmin tamamının mı göründüğü, yoksa yerini doldurup kenarlarından mı kesildiği: yerini dolduran bir resme hem bir genişlik hem bir yükseklik ver.

### image

> The picture. A system symbol is drawn in the content colour of where it stands, but for the parts that have a colour of their own.
Resim. Bir sistem simgesi, kendi rengi olan parçaları dışında, durduğu yerin içerik rengiyle çizilir.

### interpolation

> How smooth the picture is drawn at another size than its own.
Resmin kendi boyutundan başka bir boyutta ne kadar yumuşak çizildiği.

### tagKey

> The picture's automation key: it is `Image_<tagKey>`. Without one it has no tag.
Resmin otomasyon anahtarı: resim `Image_<tagKey>` olur. Anahtar verilmezse etiketi olmaz.

### tint

> A colour the whole picture is drawn in, or nil for its own colours.
Resmin tamamının çizildiği bir renk; kendi renkleri için nil.

> Makes a picture of a drawing, which is as sharp at any size.
Bir çizimden, her boyutta aynı keskinlikte bir resim kurar.

### tint

> What the drawing is drawn in: the content colour of where it stands unless given.
Çizimin çizildiği renk: verilmezse durduğu yerin içerik rengi.

### vector

> The drawing.
Çizim.
