Bileşenlerin olayları: bir basış, bir değişim, açılan bir menü. Olay kimliğiyle anlatılır, içeriğiyle değil: hangi bileşen, ne oldu, otomasyon etiketi, ekranın adı. Yazılan ya da okunan bir metin olaya girmez; seçilen bir şey, uygulamanın ona verdiği anahtarla girer.

- **Olay.** `PantrixUIEvent`'in `component`'i, `action`'ı, `testTag`'i, `screen`'i ve `props`'u, daha fazlasını söyleyen değerleri vardır. `tagKey` verilmeyen bir bileşenin etiketi yoktur; `screen`, içinde durduğu `PantrixTestScope`'tur.
- **Gittiği yer.** `PantrixTheme(analytics:)`'e uygulamanın `PantrixAnalytics`'e uyan bir nesnesi verilir ve her olay onun `track(_:)`'ine gelir: uygulamanın analitik ürününe ya da bir günlüğe. İçteki bir tema dıştakininkine bildirir; hiçbir temaya verilmemişse olaylar atılır (`.noOp`).
- **Tek nesne, saklanan.** Onu bir sınıf yap ve bir `@State`'te ya da uygulamanın kendisinde sakla: her çizilişinde bir başkası verilen tema, içindeki her şeyi yeniden çizer.
- **Uygulamanın kendi olayı.** `theme.analytics` aynı yerdir: uygulama kendi olayını da oraya gönderir.
- **Uygulamanın anahtarları.** Bir tablonun satırı, bir seçeneğin değeri, bir ağacın düğümü olaya anahtarıyla girer: anahtar kişisel veri olmamalı. Bir bileşenin ne bildirdiği kendi sayfasında, "Otomasyon"un altında yazar.

## AnalyticsOfComponents: Bileşenlerin olayları
Bileşenlerin olayları. İçteki tema olayları bir listeye verir: düğmeye bas ve anahtarı çevir, son olaylar altta yazar, en yenisi üstte. Olayda bileşenin adı, ne olduğu ve otomasyon etiketi vardır; düğmenin türü ve anahtarın açılıp açılmadığı gibi Pantrix'in kendi değerleri de.

## AnalyticsOfTheApp: Uygulamanın kendi olayı
Uygulamanın kendi olayı. Paylaş düğmesi temanın olay yerini `theme.analytics` ile okur ve kendi olayını oraya gönderir: bileşeni, ne olduğu, ekranı ve bir de `props`. Bileşenlerin olaylarıyla aynı yere gider: onun altında düğmenin kendi olayı durur.
