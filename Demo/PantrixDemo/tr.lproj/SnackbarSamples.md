Uygulamanın az önce yaptığı bir şeyi söyleyen kısa bir mesaj: "Konuşma arşivlendi", "Değişiklikler kaydedildi". En fazla bir eylemi vardır, odağı almaz ve uygulamayı durdurmaz.

Bir snackbar çizilmez, istenir: `PantrixSnackbarState.show` onu kuyruğa koyar, bir `PantrixSnackbarHost` da sırası gelince ekrana getirir. Sunucu çoğunlukla uygulamanın kökünde tek bir tanedir; kuyruğu verilen `PantrixScaffold` onu kendisi kurar ve kuyruğu içindeki her ekrana environment'ın `pantrixSnackbars`'ı ile verir.

- **Sırayla, teker teker.** Ekranda tek bir snackbar olur; ötekiler istendikleri sırayla bekler. `show` bir `async` fonksiyondur: snackbar gidince, nasıl gittiğini döndürür.
- **Bir eylem.** `actionLabel` snackbar'a tek bir eylem koyar: "Geri al". Sonuç, eyleme basıldıysa `.actionPerformed`, değilse `.dismissed` olur.
- **Süre.** Eylemsiz snackbar dört saniyede gider (`.short`); `.long` on saniyedir. Eylemli olan, eylem yapılana ya da kapatılana kadar kalır (`.untilDismissed`) ve bir kapatma düğmesi taşır. Bir parmak ya da imleç snackbar'ın üstündeyken süre bekler, sonra baştan başlar.
- **Altı ton.** `tone` rengi, ikonu ve duyuruluşu birlikte seçer. Anlam taşıyan dört tonun (`.info`, `.success`, `.warning`, `.danger`) ikonu vardır; `.primary` ve varsayılan `.neutral` ikonsuzdur.
- **Gitmenin yolları.** Süresi dolar, eylemine ya da kapatma düğmesine basılır, yana kaydırılır, üstünde VoiceOver'ın çıkış hareketi yapılır ya da uygulama onu kaldırır (`PantrixSnackbarData.dismiss`).
- **Yeri.** Üst kenarda, ortada çıkar; `PantrixSnackbarStyle(placement:)` onu bunun yerine alt kenara ya da alt köşelerden birine koyar. Pencerenin güvenli alanının içinde kalır.
- **Renk sunucunundur.** `PantrixSnackbarColors` snackbar'a değil sunucuya verilir ve o sunucunun her snackbar'ını boyar; ikon ve duyuruluş yine tondan gelir.
- **VoiceOver.** Snackbar, okunanı kesmeden duyurulur; yalnızca `.danger` tonu araya girer.
- **Dialog ve sheet'in altında.** Snackbar uygulamanındır: sunucunun üstüne açılan bir dialog ya da sheet onu örter.

## SnackbarMessage: Bir mesaj
En az yazılan: bir mesaj. Kuyruk buraya parametreyle gelmez; scaffold onu içindeki her ekrana verir ve ekran onu environment'tan okur (`pantrixSnackbars`). `show` bir `async` fonksiyondur, bu yüzden bir `Task`'ın içinde çağrılır. Eylemsiz snackbar dört saniyede kendiliğinden gider.

Bir düğmeye basılınca başlatılan `Task` ekranla birlikte bitmez: sayfadan çık, snackbar kalır. Ekranıyla birlikte gitmesi gereken bir snackbar, ekranın saklayıp iptal ettiği bir task'ta ya da `.task` içinde istenir. Scaffold'un dışında, kuyruğu veren kimse yokken, `snackbars` nil'dir ve düğme bir şey yapmaz.

## SnackbarTones: Tonlar
Snackbar'ın altı tonu: her düğme uygulamanın kuyruğundan o tonda bir snackbar ister. `tone` temanın bir rolünün rengini, anlam taşıyan dört tonda bir ikonu ve duyuruluşu seçer: `.danger` VoiceOver'ın o an okuduğunu keser, ötekiler kesmeden duyurulur. Snackbar her tonda dolu çizilir: rolün soluk `container`'ı ile değil, `color` ve `onColor`'ı ile.

Eylemli olanlar eylem yapılana ya da kapatılana kadar kalır, eylemsizler dört saniyede kendiliğinden gider. Art arda basılan düğmelerin snackbar'ları sırayla, teker teker gelir. Her birinin nasıl gittiği düğmelerin altına yazılır.

## SnackbarUndo: Eylem ve sonucu
`actionLabel` snackbar'a tek bir eylem koyar. `show`, snackbar gidince nasıl gittiğini döndürür: eyleme basıldıysa `.actionPerformed`; süresi dolduysa, kapatıldıysa ya da uygulama onu kaldırdıysa `.dismissed`. "Geri al"a basılınca konuşma gelen kutusuna döner.

Eylemli snackbar kendiliğinden gitmez: birkaç saniye, bazı insanların eyleme ulaşmasına yetmez. Varsayılan süresi bu yüzden `.untilDismissed`'dır ve bir kapatma düğmesi taşır.

## SnackbarDurations: Süre ve kapatma düğmesi
`duration`, kimse bir şey yapmadığında snackbar'ın ne kadar kalacağını söyler: `.short` dört, `.long` on saniye; `.untilDismissed` kapatılana kadar. Kapatılana kadar kalan snackbar bir kapatma düğmesi taşır; `closeButton: true` onu kısa bir snackbar'a da koyar.

Parmağını, bir iPad'de imleci, snackbar'ın üstünde tut: süre bekler, bırakınca baştan başlar. Snackbar'ı yana kaydırmak onu süresini beklemeden gönderir.

## SnackbarQueue: Sırayla gelen snackbar'lar
Üç snackbar art arda istenir; ekrana istendikleri sırayla, teker teker gelirler. `show` kendi sırası gelip geçene kadar bekler. Sırayı uygulamanın tek kuyruğu tutar: başka bir örneğin istediği snackbar da aynı sıraya girer.

"Kalanlardan vazgeç" bu örneğin task'larını iptal eder: `show`'u çağıran task iptal edilince ekrandaki snackbar gider, sırası gelmemiş olanlar hiç gösterilmez.

## SnackbarDismissedByTheApp: Uygulamanın kaldırdığı snackbar
Kimi snackbar'ı kullanıcı değil uygulama kaldırır: bağlantı geri geldiğinde "Çevrimdışısın" demenin anlamı kalmaz. `PantrixSnackbarState.current` ekrandaki snackbar'dır, yoksa nil; `dismiss()` onu götürür ve `show`, `.dismissed` döndürür. "Bağlantı geldi" yalnızca bu örneğin snackbar'ı ekrandayken açıktır.

Bu snackbar kapatılana kadar kalır ve kapatma düğmesi yoktur (`closeButton: false`); yana kaydırmak onu yine de gönderir.

## SnackbarOwnColors: Sunucuya verilen renk
Renk snackbar'a değil, onu gösteren sunucuya verilir: `PantrixSnackbarHost(state, colors: PantrixSnackbarColors(container: …, content: …))`. Uygulamanın sunucusu kökte durduğu için anahtarın söylediği de orada, demo'nun kendi ayarlarında (`DemoSettings`) tutulur; sunucu ona bakar. Açıkken her snackbar aynı dolguyla çizilir; ikonu ve nasıl duyurulduğu yine tonundan gelir.

Anahtarı aç, sonra buradan ya da "Tonlar"dan bir snackbar iste. Anahtar düğmenin altında, snackbar'ın çıktığı kenardan uzakta durur.

## SnackbarOwnHost: Kendi sunucusu: yer, stil ve renk
Sunucu çoğunlukla uygulamanın kökünde tek bir tanedir. Burada, parametrelerinin ne yaptığını göstermek için, bir kutunun içinde kendi kuyruğuyla ikinci bir sunucu var: kuyruk bir `PantrixSnackbarState`'tir, `PantrixSnackbarHost` onu gösterir. Sunucu kutunun `ZStack`'inin son çocuğudur: verilen yeri doldurur ve içeriğin üstünde durur.

`style` yeri ve geometriyi değiştirir: `placement` dört yerden birini seçer, `maxWidth` snackbar'ı 320 puntoda tutar. Dar bir kutuda snackbar kutuyu doldurur; baş, orta ve son yalnızca geniş bir kutuda ayrılır. `colors` bu sunucunun her snackbar'ını boyar: dolgu uygulamanın kendi moru, ikon yine tonun.

Kuyruğun gösterdiği snackbar `current`'tır (`PantrixSnackbarData`): kutunun altındaki satır mesajını yazar ve "Kaldır" onu `dismiss()` ile kapatır, süresini beklemeden.
