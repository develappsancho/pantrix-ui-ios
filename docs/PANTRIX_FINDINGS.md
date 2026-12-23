# 🔎 Pantrix UI Bulguları

Bu belge, bu kütüphane yazılırken Pantrix UI'ın Compose Multiplatform kütüphanesinde görülen eksikleri ve hataları tutar.
Ölçü o kütüphanedir: burada aynısı yazılırken ya da ikisi yan yana konurken göze çarpan bir şey oraya yazılmaz, buraya
yazılır.

*   **Ne girer:** o kütüphanenin bir bileşeninde, token'ında ya da sözcüğünde yanlış ya da eksik olan. Yalnızca bu kütüphanenin
    olan [OPEN_ITEMS.md](./OPEN_ITEMS.md)'ye girer.
*   **Nasıl tutulur:** her madde nerede olduğunu, ne olduğunu, önerilen düzeltmeyi ve durumunu söyler. Düzeltme o kütüphanenin
    kendi kurallarıyla ve sahibinin onayıyla yapılır; buraya, izlenen commit onu içerince gelir. Kapanan madde silinmez:
    işaretlenir ve ne zaman, neyle kapandığı yanına yazılır.
*   **Yazarken:** bu depo açıktır, o depo değil. Bir bulgu bileşenin adını ve gördüğünü söyler, o deponun kodunu ya da
    dosyalarının yerini değil.
*   **İşaretler:** `[ ]` açık, `[x]` kapandı.

## 1. Bileşenler

*   [x] **Seçim yokken saat seçici, seçilemeyen saatlerle açılıyor (2026-12-23).**
    *   Nerede: `PantrixTimePicker`; burada da aynıydı.
    *   Ne: seçim yokken sütun ilk değerini üst satırdan gösterir. `minTime` 09:00 olan bir seçicide görünen beş saatin hepsi
        (00–04) soluktur; seçilebilen ilk saat ancak kaydırılınca görünür.
    *   Öneri: seçim yokken sütun seçilebilen ilk değerden başlasın, iki kütüphanede birlikte.
    *   Durum: kapandı (2026-12-23). İki kütüphanede birlikte düzeltildi, sahibinin sözüyle; o kütüphanenin commit'i 5.
        aşamanın sonunda izlenir.
    *   Kural: her sütun seçilebilen ilk değeri üst satırda göstererek açılır; o değer sütunun sonuna yakınsa sütun sonunda durur
        (`minTime` 22:30: 23 orta satırda). Saat alanının seçicisi şimdiki saatin çevresinde açılmaya devam eder, ama o saatin
        seçilebilen hiçbir dakikası yoksa bütün sütunlar seçilebilen ilk değerden açılır. Seçilen değerin orta satıra kayması
        değişmez.
*   [x] **Arapçada Elastic seçicinin sayı kutuları Batı rakamlarıyla açılıyor (2026-12-23).**
    *   Nerede: `PantrixElasticDatePicker`'ın hızlı menüsü, göreli ucu ve kendiliğinden yenilemesi; burada da aynıydı.
    *   Ne: alanın kendisi "آخر ١٥ دقيقة" derken hızlı menünün kutusu "15", yenilemeninki "5" yazıyor. Tarih ve saat alanları dilin
        rakamlarını kullanıyor.
    *   Öneri: kutular da dilin rakamlarıyla (`strings.digits`) açılsın, iki kütüphanede birlikte.
    *   Durum: kapandı (2026-12-23). İki kütüphanede birlikte düzeltildi, sahibinin sözüyle; o kütüphanenin commit'i 5.
        aşamanın sonunda izlenir.
    *   Kural: üç kutu da dilin rakamlarıyla açılır. Yazılan, hangi yazının rakamıyla olursa olsun dilin rakamlarına çevrilir:
        rakam olmayanlar atılır, en çok dört rakam kalır, baştaki sıfır durur. Türkçede "٤٥" 45, Arapçada "4x5" ٤٥ olur.
