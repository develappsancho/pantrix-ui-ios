Görünür kalmak için küçülen metin: bir tutar, bir başlık, bir ad. Yerine sığdığı sürece stilinin boyutundadır; sığmadığında, bütünü görünecek en büyük boyuta iner ve kısaldıkça yeniden büyür.

Geri kalan her şeyde `PantrixText`'tir: temanın yazı ölçeği, durduğu yerin rengi, VoiceOver'a söylediği rol.

- **Tek satır.** Aksi söylenmedikçe metin tek satırdır (`maxLines: 1`) ve verilen genişliğe sığdırılır.
- **Birden çok satır.** `maxLines` büyütülünce metin önce satırlara bölünür, satırlar yetmeyince küçülür.
- **Kutusuna sığan metin.** `maxLines: .max` satır sayısını yüksekliğe bırakır: metin verilen genişliğe ve yüksekliğe birlikte sığdırılır.
- **En küçük boyut.** Metin `minFontSize`'a inince küçülmeyi bırakır ve sığmayan kısmı `overflow`'un dediği yerde kesilir. Verilmezse temanın `footnote` boyutudur; punto ile verilir ve stilin kendi boyutu gibi Dynamic Type ile büyür.
- **Sığacağı yer.** Metin, yeri kendisinden dar olduğunda küçülür: bir `frame`'de, bir yığında, pencerede; satır sayısı serbestse bir yükseklik de ister. Önüne istediği kadar genişlik konan metin, yana kayan bir `ScrollView`'da ya da `fixedSize()` altında, hiç küçülmez.
- **Biçimli metin.** `AttributedString` alan ikinci bir `PantrixAutoText` vardır. Kendi yazı tipi olan bir parça metnin geri kalanıyla birlikte küçülür ve ona olan oranını korur.
- **İlk karede.** Boyut metin yerleştirilirken bulunur: metin ilk karede de sığmış hâliyle çizilir.
- **Otomasyon.** `tagKey` verilen metin `AutoText_<tagKey>` etiketini taşır. Anahtar verilmeyen metin etiketlenmez.

## AutoTextFitsItsRoom: Yerine sığan metin
Aynı ad, giderek daralan üç yerde, `title` stiliyle. Yeri yettiği sürece metin stilinin boyutundadır. Yetmeyince tek satırda, bütünü görünecek en büyük boyuta iner. En küçük boyutunda, temanın `footnote` boyutunda da sığmazsa küçülmeyi bırakır ve sığmayan kısmı üç noktayla kesilir.

Yeri metne çevresindeki `frame` verir: burada bir genişlik. Gri zemin o yeri gösterir.

## AutoTextBalance: Tek satırda küçülen bakiye
En büyük stilde bir bakiye. "Hane ekle" tutarı uzatır: tutar satıra sığdığı sürece stilinin boyutundadır, sığmayınca tek satırda kalacak kadar küçülür; "Hane sil" ile yeniden büyür. Altındaki soluk satır aynı metnin küçülmeyen hâlidir, bir `PantrixText`: sığmayınca kesilir.

Kuruş ve para birimi tutarın yarı boyutundadır, kendi yazı tipleriyle. Metin bütün olarak küçülür: tutar küçülünce onlar da küçülür ve yarısı kadar kalır. `@ScaledMetric` onları her Dynamic Type boyutunda da öyle tutar.

## AutoTextTwoLines: En çok iki satırda bir başlık
En çok iki satıra sığdırılan bir başlık: `maxLines: 2`. Metin önce iki satıra bölünür; iki satır yetmeyince küçülür. `minFontSize` temanın `body` boyutudur: başlık ondan küçük yazılmaz, orada da sığmazsa üç noktayla kesilir.

Küçülse de bir başlıktır: `role: .heading(level: 2)` ile VoiceOver'a öyle bildirilir. Başlığın yeri en fazla 420 punto genişliğindedir.

## AutoTextInABox: Kutusuna sığan paragraf
Yüksekliği belli bir kutuya sığdırılan bir paragraf. `maxLines: .max` satır sayısını kutunun yüksekliğine bırakır: metin, stilinin boyutunu aşmadan, 96 puntoluk kutunun genişliğine ve yüksekliğine birlikte sığacak en büyük boyutta yazılır. Pencere daralınca kutu daralır, yazı da küçülür.

İç boşluk metinle kutunun arasındadır; metin, boşluktan kalan yere sığdırılır.

## AutoTextMinFontSize: En küçük boyut
Aynı metin, aynı 200 puntoluk yerde üç kez; yalnızca `minFontSize` farklı. Metin o boyuta inince küçülmeyi bırakır: en küçük boyut ne kadar küçükse metin o kadar küçülebilir ve o kadar çoğu görünür.

İlkinin en küçük boyutu 16 puntodur. İkincisine verilmedi: temanın `footnote` boyutudur. Üçüncüsününki stilin kendi boyutundan hesaplandı: `title` boyutunun onda dördü.

## AutoTextInTiles: Yan yana kutularda, bir dolgunun üstünde
Yan yana iki kutuda birer sayı, `headline` stiliyle. Kutular genişliği eşit paylaşır ve her sayı kendi kutusuna sığdırılır: kısa olan stilinin boyutunda kalır, uzun olan küçülür.

Renk verilmedi. `PantrixText` gibi, metin durduğu yerin içerik rengini alır: `primary` ile doldurulmuş kutuda o dolgunun üstünde okunan renkle yazılır.
