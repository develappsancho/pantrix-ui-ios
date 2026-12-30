Bir klavye kısayolunun tuşları, her biri kendi kapağında: bir menünün, bir kısayol listesinin ya da bir ipucunun kısayolu yazdığı gibi. Kısayol bir `PantrixShortcut`'tır; kapaklar Apple'ın tuşlarını yazdığı simgeleri ve sırayı alır.

- **Apple'ın yazışı.** `⌥` `⇧` `⌘` `F`: basılı tutulan tuşlar simgeleriyle, tuşun kendisi en sonda. Sıra ve adlar `keys()`'indir.
- **Bir karakter.** `PantrixShortcut(character: "?")` bir tuş değil, bir karakterdir: kapağında kendisi yazar.
- **Boşluk.** Tuşların adları her dilde üstlerinde yazandır; üstünde adı olmayan boşluk tuşu temanın dilinde yazılır: "Space", "Boşluk".
- **VoiceOver.** Kısayol bir kez, yazıldığı gibi okunur (`written()`): "⌘K". Kapaklar basılmaz ve Tam Klavye Erişimi onlarda durmaz.
- **İki boyut.** `.medium` bir kısayol listesi için, `footnote` stiliyle; `.small` bir menü satırının sonu ya da bir tooltip için, `caption` ile.
- **Cümlenin içinde.** Kapakların ilk taban çizgisi tuşlarınındır: `.firstTextBaseline`'a hizalanan bir `HStack`'te yanındaki yazıyla aynı çizgide durur.
- **Renk ve stil.** `PantrixKeycapsColors` ile verilen renk kullanılır, verilmeyen temanınki kalır: dolgu `background`, kenar `border`, tuş `textSecondary`. `PantrixKeycapsStyle` köşeyi, kenarı, kapaklar arasını ve her boyutun ölçüsünü değiştirir.
- **Otomasyon.** `tagKey` ile kapaklar `Keycaps_<tagKey>` olur; anahtar verilmezse etiketlenmez.

## KeycapsCommands: Bir komutun kısayolu
Komutların listesi: adı satırın başında, kısayolu kapaklarda, satırın sonunda. Basılı tutulan tuşlar, kısayol kodda nasıl yazılmış olursa olsun, simgeleriyle ve Apple'ın sırasıyla çizilir: `⌥` `⇧` `⌘`.

## KeycapsInASentence: Bir cümlenin içinde
Küçük kapaklar bir cümlenin içinde: üç parça da `.firstTextBaseline`'a hizalanan bir `HStack`'te aynı taban çizgisinde durur. Uzun bir paragraf kırılırken kapakları yanına almaz; kısa bir ipucu içindir.

## KeycapsOwnLook: Kendi renkleri ve ölçüleri
Kendi renkleri ve ölçüleriyle: bilgi dolgusunun üstünde, dolgusuz ve kenarı yazının renginde kapaklar; kapaklar arasında daha az yer, daha geniş kapaklar.
