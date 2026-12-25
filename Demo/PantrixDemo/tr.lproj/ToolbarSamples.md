Bir ekranın ya da bir bölümünün yapabildikleri bir satırda: sözcüklü düğmeler, simge düğmeleri, menü açan düğmeler ve gruplarının arasında çizgiler. Sığmayan, sonundaki "…" düğmesinin menüsüne düşer.

- **Öğeler.** Bar'a bir `PantrixToolbarItem` listesi verilir: `.button` sözcüklü bir düğmedir, önünde bir simgesi ve bir `PantrixButtonVariant`'ı olabilir; `.iconButton` yalnızca simgedir; `.menu` bir seçimin menüsünü açar; `.divider` iki grubun arasındaki çizgidir.
- **Sığmayan.** Öğeler en düşük `priority`'den başlayarak, eşitlerden sondaki önce, birer birer yer açar: simgesi olan sözcüklü düğme simgesine iner, sözcükleri ipucu ve VoiceOver'ın okuduğu ad olur; yine sığmazsa menüye düşer, bir sonraki ancak ondan sonra bir şey bırakır. Önceliği yüksek düğme, düşük olanın bırakacak yeri oldukça sözcüklerini korur.
- **Menü.** "…" menüsünde düşenler verildikleri sırayla, altlarında `menuItems`, menünün her zaman tuttuğu satırlar. Bir `.menu` orada tek satırdır; satırlarını menünün yerinde, geri dönen bir satırın altında açar. Düşen olmazsa ve menünün kendi satırı yoksa "…" düğmesi de yoktur.
- **Başı ve sonu.** `start` bar'ın başında, `end` sonunda, "…" düğmesi en sonda. Bir çizgi yalnızca iki yanında bir şey varken çizilir.
- **VoiceOver.** Bar, `accessibilityLabel` adıyla tek bir gruptur.
- **Klavye.** Tam Klavye Erişimi'nde sol ve sağ ok düğmeden düğmeye gider, "…" en sonda; Home ve End ilk ve son düğmeye götürür. Hiçbiri bir şeye basmaz.
- **Otomasyon.** `tagKey` ile bar `Toolbar_<tagKey>`, öğeleri bar'da da menüde de `Action_<key>`, "…" düğmesi `More_actions` olur.
- **Stil ve renk.** `PantrixToolbarStyle` öğeler arasını ve çizginin boyunu, `PantrixToolbarColors` çizginin rengini verir; `buttonSize` düğmelerin boyudur.

## ToolbarDocument: Bir belgenin eylemleri
Bir belgenin eylemleri, seçilen genişlikte: geniş bar'da hepsi sözcükleriyle; daraldıkça en düşük öncelikli düğme önce simgesine iner, sonra "…" menüsüne düşer, ardından bir sonraki. Kopyala düğmesi en yüksek öncelikte, en son düşer.

Genişlik bar'ın en çok alacağı yerdir: dik tutulan bir iPhone'da kart bunların ilkinden dardır ve orada bir şeyler çoktan düşmüştür.

## ToolbarMenus: Bir seçimin menüsü ve menünün kendi satırları
Bir seçimin menüsü: belgenin biçimi, seçili olan işaretli. Menünün kendi satırları, belgeyi paylaşmak ve kapatmak, her genişlikte "…" düğmesinin arkasındadır; dar bar'da biçimin düğmesi de oraya düşer ve satırlarını menünün yerinde açar.

Biçimin düğmesi yalnızca seçili biçimi yazar, "JSON"; VoiceOver onu `accessibilityLabel` ile "Belgenin biçimi" diye okur. "Doğrula" da öyle: bar'da da "…" menüsünde de "Belgeyi doğrula".

## ToolbarViews: Gösterilen görünümün düğmesi
Belgenin görünümleri: her biri bir düğme, gösterilen `selected`. Seçili düğme varyantı ne olursa olsun `.soft`'un açık dolgusuyla çizilir ve VoiceOver'a bir sekme gibi seçili olduğu söylenir; dar bar'da "…" menüsünde işaretli bir satırdır. Seçili olmayan bir düğme ötekiler gibi okunur.

## ToolbarOwnLook: Kendi stili ve rengi
Kendi stiliyle: küçük düğmeler, aralarında daha az yer, daha kısa ve uygulamanın renginde bir çizgi.
