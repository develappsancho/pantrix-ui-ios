## PantrixAvatar

> A person or a thing as a small round picture: its photo, or its initials while there is none, or an icon.
Bir kişi ya da bir şey, küçük yuvarlak bir resim olarak: fotoğrafı, fotoğrafı yokken baş harfleri ya da bir ikon.

> The initials and the icon stand under the picture, and show while it is not there yet.
Baş harfler ve ikon resmin altında durur ve resim henüz gelmemişken görünür.

### accessibilityLabel

> Who or what it is, for a screen reader, or nil where the name is written beside it, which hides the avatar from them.
Kim ya da ne olduğu, ekran okuyucu için; adın yanında yazdığı yerde nil, bu da avatarı ekran okuyucudan gizler.

### colors

> The avatar's own colours, in place of its tone's.
Avatarın kendi renkleri, tonununkilerin yerine.

### icon

> What stands where there are no initials.
Baş harflerin olmadığı yerde duran.

### image

> The picture, which fills the avatar and is cut to its shape.
Resim; avatarı doldurur ve onun şekline kesilir.

### initials

> The letters that stand for a name. The first two are written.
Bir adın yerini tutan harfler. İlk ikisi yazılır.

### size

> The avatar's width and height: its style's unless given.
Avatarın genişliği ve yüksekliği: verilmezse stilininki.

### style

> This avatar's own changes to the theme's `PantrixAvatarStyle`.
Bu avatarın, temanın `PantrixAvatarStyle`'ında yaptığı değişiklikler.

### tagKey

> The avatar's automation key: the avatar is `Avatar_<tagKey>`. Without one it has no tag.
Avatarın otomasyon anahtarı: avatar `Avatar_<tagKey>` olur. Anahtar verilmezse etiketi olmaz.

### tone

> The role the avatar is filled in.
Avatarın doldurulduğu rol.

## PantrixAvatarTone

> The role an avatar without a picture is filled in: people told apart by a colour, or a state.
Resmi olmayan bir avatarın doldurulduğu rol: bir renkle ayırt edilen kişiler ya da bir durum.

### primary

> The brand's.
Markanınki.

### info

> The colour of something to know.
Bilinmesi gereken bir şeyin rengi.

### success

> The colour of something that went well.
İyi giden bir şeyin rengi.

### warning

> The colour of something that needs a look.
Bakılması gereken bir şeyin rengi.

### danger

> The colour of something that went wrong.
Ters giden bir şeyin rengi.

### neutral

> No more than a ground for the initials.
Baş harfler için bir zemin, daha fazlası değil.

## PantrixAvatarStyle

> `PantrixAvatar`'s geometry.
`PantrixAvatar`'ın geometrisi.

> A style that sets what it is given of `size`, `shape`, `initialsScale`, `iconScale`, `borderWidth` and `initialsWeight`.
Şunlardan verilenleri belirleyen bir stil: `size`, `shape`, `initialsScale`, `iconScale`, `borderWidth` ve `initialsWeight`.

### size

> The avatar's width and height: 40 points unless a brand or a theme sets another.
Avatarın genişliği ve yüksekliği: bir marka ya da bir tema başkasını vermedikçe 40 punto.

### shape

> The avatar's shape: a circle unless a brand or a theme sets another.
Avatarın şekli: bir marka ya da bir tema başkasını vermedikçe bir daire.

### initialsScale

> How large the initials are set, as a share of the avatar's size.
Baş harflerin ne kadar büyük yazıldığı, avatarın boyutunun bir payı olarak.

### iconScale

> How large the icon is, as a share of the avatar's size.
İkonun ne kadar büyük olduğu, avatarın boyutunun bir payı olarak.

### borderWidth

> How thick the edge of an avatar that has one is.
Kenarı olan bir avatarın kenarının ne kadar kalın olduğu.

### initialsWeight

> The initials' weight: the theme's `label` weight unless given.
Baş harflerin kalınlığı: verilmezse temanın `label` kalınlığı.

### scaled

> Nothing here is air: a face is as large at any density.
Burada hava yoktur: bir yüz her yoğunlukta aynı büyüklüktedir.

## PantrixAvatarColors

> What a `PantrixAvatar` is painted with, for one that does not take its tone's: a colour that is set is used, and one that is left out stays the tone's.
Tonununkileri almayan bir `PantrixAvatar`'ın boyandığı renkler: verilen renk kullanılır, verilmeyen tonunki olarak kalır.

> Colours that set what they are given of `container`, `content` and `border`.
Şunlardan kendilerine verilenleri ayarlayan renkler: `container`, `content` ve `border`.

### container

> The fill behind the initials and the icon: the tone's `color`.
Baş harflerin ve ikonun arkasındaki dolgu: tonun `color`'ı.

### content

> The initials' and the icon's colour: the tone's `onColor`, or the colour that reads on a `container` that is given.
Baş harflerin ve ikonun rengi: tonun `onColor`'ı, ya da verilen bir `container`'ın üstünde okunan renk.

### border

> The edge, drawn over a picture too: none unless given.
Kenar; bir resmin de üstüne çizilir: verilmezse yoktur.
