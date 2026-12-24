Uygulamanın bütün komutları tek bir yerde, adlarıyla bulunur ve klavyeden çalıştırılır: `⌘K`'nın açtığı panel. Bu demo'da da, bağlı bir klavyeyle, `⌘K` her sayfada bütün sayfaları listeleyen bir palet açar.

- **Modal bir panel.** Bir dialog gibi: arkasında bir scrim, odak içinde; Escape ve scrim'e basmak onu kapatır. Gösterilip gösterilmediği ekranın durumudur (`visible`). Bir komutu seçmek paleti kendiliğinden kapatmaz: `onRun`, komut işini yapmadan önce paletin kapatıldığı yerdir.
- **Üstte durur.** Pencerenin üst kısmında, ortada: yazdıkça liste altında kısalır ve uzar, alan yerinde kalır. Bir iPhone'da kenar payları kadar geniştir ve klavyenin üstünde biter.
- **Komutlar.** Bir `PantrixCommand`'ın `key`'i her dilde aynıdır; `label` okunan adı, `group` altında durduğu başlığı, `icon` önündeki ikonu, `shortcut` sonundaki kısayolu, `keywords` onu bulduran başka sözleri, `supportingText` etiketin altındaki ikinci satırı verir.
- **Arama.** Yazılan her söz etiket, grup, anahtar sözcükler ya da ikinci satırda aranır; büyük küçük harf temanın diline göre karşılaştırılır (Türkçede İ ile i, I ile ı). Grupların sırası korunur, her grubun içinde baştan ve bir sözün başından eşleşenler öne geçer; bulunan harfler daha kalın yazılır.
- **Klavye.** Alan odağı tutar; aşağı ve yukarı ok çalıştırılabilen komutlar arasında gider ve uçlarda durur, Page Down ve Page Up beşer beşer gider. Return, ekrandaki klavyenin Git tuşu ve satıra basmak komutu çalıştırır. Her açılışta alan boştur ve vurgu ilk çalıştırılabilen komuttadır.
- **Satırın uçları.** `leading` ikonun yerine kendi işaretini, `trailing` etiketin ardına bir etiket ya da kısa bir değer koyar; `monospace` etiketi kodun yazısıyla yazar.
- **Grupların sözleri.** `groups` (`PantrixCommandGroup`) bir grubun başlığının sonuna bir sayı (`count`), altına yer tutucular (`loading`) ve komutlarının altına bir not (`note`) koyar. Yüklenen ama komutu olmayan grup da görünür.
- **Alt satır ve boş yer.** `footer` listenin altına, `empty` hiçbir şey eşleşmediğinde listenin yerine uygulamanın kendi parçalarını koyar.
- **Bir iPhone'da.** `presentation: .fullScreen` paleti bütün pencereye yayar ve alanın yanına temanın "Vazgeç" düğmesini koyar; `.adaptive` bunu dar pencerede yapar.
- **Devre dışı.** `enabled: false` olan komut listededir, soluk yazılır; oklar onu atlar ve çalışmaz.
- **Kısayollar.** `PantrixShortcut` bir tuşu ve onunla basılanları tutar: Command, Shift, Option. Satırın sonunda sistemin yazdığı gibi yazılır: `⇧⌘K`. `onShortcut` bir kısayolu, `commandShortcuts` listedeki her komutun kısayolunu bağlar; ikisi de odak nerede olursa olsun duyulur ve Command basılı tutulurken iOS onları listeler.
- **VoiceOver.** Palet açılınca temanın komut listesi adıyla duyurulur. Vurgulanan satır seçilidir, gruplar başlıktır, kısayol satırın değeri olarak okunur; yazdıkça kaç komut kaldığı söylenir.
- **Boyut.** Panel en çok 400 punto genişlikte ve 420 punto yüksekliktedir, satırları 44 puntodur. Üçünü de `style` (`PantrixCommandPaletteStyle`) değiştirir, ama hiçbir satır bir parmağın istediği 44 puntodan kısa olmaz.

## CommandPaletteCommands: Gruplar, kısayollar ve anahtar sözcükler
Bir dosya düzenleyicisinin komutları, gruplarıyla. Düğmeyle açılır; yazdıkça liste daralır, bir satıra basmak komutunu çalıştırır ve palet kapanır. Bağlı bir klavyeyle liste oklarla gezilir ve Return vurgulanan komutu çalıştırır. "Sil" şu an çalıştırılamaz: listededir ama oklar onu atlar. "Görünüm ayarları"nı "tema" ya da "karanlık" yazarak da bulursun: anahtar sözcükleri bunlardır. İki komutun etiketinin altında ne yaptığını söyleyen ikinci bir satır var (`supportingText`); arama onu da okur: "adres" yaz.

## CommandPaletteShortcuts: Komutların kendi kısayolları
Komutların kendi kısayolları: aynı liste hem paletin gösterdiği hem klavyenin çalıştırdığıdır. Bağlı bir klavyeyle `⌘B` "Kalın"ı, `⌘I` "İtalik"i çalıştırır, alana yazarken de; harf alana yazılmaz. `commandShortcuts`'ın ardına yazıldığı görünüm ekrandayken, odak nerede olursa olsun duyulurlar: bütün uygulama için kökte durmaları gerekir.

## CommandPaletteSearched: Sunucunun bulduğu komutlar
Paletin bulamadığını uygulama arar: yazılan `query`'dedir, uygulama onu okur ve sunucusuna sorar. Buradaki sunucu yarım saniyede yanıtlayan bir taklittir. Yanıt beklenirken alanın sonunda bir spinner durur ve boş liste arandığını söyler (`searching`). Sunucunun bulduğu sorunlar `alwaysListed`'dir: palet onları yazılana göre süzmez, grubunun başında, geldikleri sırayla listeler. "4211" ya da "anahtar" yaz; sayfalar her zamanki gibi süzülür.

## CommandPaletteOwnWords: Kendi sözleri ve kendi renkleri
Paletin kendi sözleri ve kendi renkleri: alanın yer tutucusu ve hiçbir şey eşleşmediğinde yazılan söz çağıranın (`placeholder`, `emptyText`), vurgulanan satır uygulamanın kendi morunda. "zzz" yazınca boş listenin sözü görünür.

## CommandPaletteOwnStyle: Kendi stiliyle
Kendi stiliyle: `PantrixCommandPaletteStyle` paletin genişliğini, köşesini ve satırlarını değiştirir. Burada palet en çok 320 punto genişliktedir, köşeleri orta yuvarlaktır, satırları 56 punto yüksekliktedir ve bir ikonla etiketinin arasında 20 punto vardır; verilmeyen her alan temanındır. Bir satır, bir parmağın istediği 44 puntodan kısa olmaz.

## CommandPaletteConsole: Bir konsolun paleti
Bir konsolun paleti. Satırların ucunda kendi parçaları durur (`trailing`): bir huninin etiketi, bir ayarın değeri; bir isteğin yöntemi etiketin önündedir (`leading`) ve bir kimlik kodun yazısıyla yazılır (`monospace`).

Gruplar `PantrixCommandGroup` ile kendi sözlerini alır: "Çökmeler" hâlâ aranıyorsa başlığının altında yer tutucular durur (`loading`), bir başlığın sonunda kaç eşleşme olduğu yazar (`count`), "Eylemler"in altında bir ikonla bir not durur (`note`, `noteLeading`); başka bir şey listelenirken komutu olmasa da. Listenin altında tuşların ne yaptığı yazar (`footer`). Hiçbir şey eşleşmezse uygulamanın kendi boş yeri, aramayı temizleyen bir düğmeyle görünür (`empty`): "zzz" yaz ve çökmelerin aranması için bir saniye bekle.

Dar pencerede, dik tutulan bir iPhone'da olduğu gibi, palet bütün ekranı kaplar, alanın yanında temanın "Vazgeç" düğmesi durur (`presentation: .adaptive`).
