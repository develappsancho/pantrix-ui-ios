# 🚀 Sürüm Çıkarma Rehberi

Bu belge, kütüphanenin bir sürümünü önce yerelde denemenin, sonra herkese açık olarak çıkarmanın adımlarıdır. Kısa hali
[CONTRIBUTING.tr.md](../CONTRIBUTING.tr.md#sürüm-çıkarmak)'dedir; burada her adımda neye bakılacağı ve bir şey ters giderse ne
yapılacağı da var.

Örneklerdeki `1.1.0` çıkarılacak sürümdür. Komutlar, başka türlü yazmıyorsa, deponun kökünde çalıştırılır.

## 1. Önce bilinmesi gerekenler

*   **Bir sürüm bir etikettir.** Swift'in paket yöneticisi paketi GitHub'daki etiketten alır. Ayrıca yüklenen bir paket yoktur:
    etiket gönderildiği anda sürüm yayındadır.
*   **Gönderilen bir etiket yerinden oynamaz.** Paketi alan uygulamalar etiketi commit'iyle birlikte kilitler; etiket başka bir
    commit'e taşınırsa paket onlarda çözülmez. Yanlış çıkan bir sürüm düzeltilmez, arkasından yenisi çıkar.
*   **Araçlar git'e yazmaz.** `./pantrix release` dosyaları hazırlar ve dener; commit, push ve etiket senindir.
*   **GitHub'daki sürüm sayfası** notları ve kodlama asistanları için belge dosyasını taşır. Sayfa olmasa da paket alınır, ama
    README'deki sürüm rozeti ve "Latest" işareti o sayfadan gelir.

Numara, son sürümden beri ne değiştiğine göre seçilir:

| Ne değişti | Numara | Örnek |
| :--- | :--- | :--- |
| Yalnız düzeltmeler | Yama | 1.0.1 → 1.0.2 |
| Yeni bir bileşen, parametre ya da alan | Küçük | 1.0.2 → 1.1.0 |
| Düzeltmelerle çıkması istenen ufak bir ekleme | Yama, `--with-additions` ile | 1.0.1 → 1.0.2 |
| Bir çağrıyı bozan bir değişiklik | Ana | 1.4.0 → 2.0.0 |

Gerekenler: README'nin istediği Xcode, bir iPhone simülatörü ve depoya yazabilen bir GitHub hesabıyla açılmış `gh`.

## 2. Yerelde denemek

Bir değişikliği yayımlamadan önce gerçek bir uygulamada görmek içindir. İki yolu var; ikisinde de bu depoya bir şey yazılmaz ve
GitHub'a bir şey gitmez.

### 2.1. Hızlı yol: klasörü vermek

Değişikliği uygulamada hemen görmek için. Uygulama GitHub'daki sürüm yerine bu klasördeki kodu derler, commit bile gerekmez.

*   **Xcode'da:** Finder'dan `pantrix-ui-ios` klasörünü uygulamanın proje gezginine sürükle. Aynı adlı paketin yerine geçer;
    uygulamadaki sürüm satırına dokunulmaz. Kütüphanede yapılan her değişiklik bir sonraki derlemede uygulamadadır.
*   **Uygulama bir Swift paketiyse:** `Package.swift`'teki satır geçici olarak değişir:

    ```swift
    .package(path: "../pantrix-ui-ios")
    ```

**Bitince:** klasörü proje gezgininden çıkar ("Remove Reference", silme değil) ya da satırı geri al. `Package.resolved` da
değişmiştir; onu da uygulamanın deposunda geri al, commit'e karışmasın.

### 2.2. Sürüm gibi: yerel etiket

Uygulamanın yeni sürümü nasıl alacağını denemek için: sürüm numarasıyla, etiketten, commit'lenmiş dosyalarla. Unutulmuş bir dosya
burada belli olur. Etiket bu depoda değil, bir kopyasında atılır: buradaki bir etiket yanlışlıkla gönderilebilir, `release prepare`
de onu son sürüm sanır.

1.  Değişiklikler commit'lendikten sonra kopyayı çıkar ve etiketle:

    ```bash
    git clone . /tmp/pantrix-local/pantrix-ui-ios
    ```

    ```bash
    git -C /tmp/pantrix-local/pantrix-ui-ios tag 1.1.0
    ```

    Klasörün adı `pantrix-ui-ios` kalmalı: paket o adla tanınır.
2.  Uygulamada paketin adresini kopyaya çevir:

    ```swift
    .package(url: "file:///tmp/pantrix-local/pantrix-ui-ios", from: "1.1.0")
    ```

    Paketi hem Xcode projesi hem bir `Package.swift` alıyorsa ikisinde de aynı adres yazılır.
3.  Uygulamayı derle ve dene. Xcode'un paketi yeniden çözmesi gerekirse: **File → Packages → Reset Package Caches**.
4.  Kütüphanede bir şey düzeltirsen yeniden commit'le, kopyayı `git -C /tmp/pantrix-local/pantrix-ui-ios pull` ile yenile ve **bir
    sonraki** numarayla etiketle (`1.1.1`), uygulamada da onu iste. Aynı etiketi taşırsan uygulama, `Package.resolved` ve
    önbelleği silinene kadar eskisini kullanır. Bu numaralar yalnız kopyadadır, gerçek sürüm yine `1.1.0` olur.
5.  Bitince uygulamadaki adresi ve `Package.resolved`'ı geri al, `/tmp/pantrix-local`'ı sil.

**Bakılacaklar:** uygulama hiçbir satırı değişmeden derleniyor mu, kendi testleri geçiyor mu, ekranları eskisi gibi mi. Üçü de
evetse sürüm uygulamayı bozmaz.

## 3. Sürümü çıkarmak

### 3.1. Dal

Her sürüm `main`'den çıkan kendi dalında toplanır. Dal zaten varsa bu adım geçilir.

```bash
git switch main
```

```bash
git pull
```

```bash
git switch -c release/release-1.1.0
```

Değişiklikler bu dala girer; kullanıcının göreceği her değişiklik, aynı commit'te `CHANGELOG.md` ve `CHANGELOG.tr.md`'de
`Unreleased` ve `Yayınlanmamış` başlıklarının altına bir satır yazar.

### 3.2. Hazırla

```bash
git status --short
```

Bir şey yazmamalı: sürüm, yarım bir işin üstüne hazırlanmaz.

```bash
./pantrix release prepare 1.1.0
```

Numarayı değişiklik günlüklerine, README'lere, asistanların kurulum belgesine ve demo'ya yazar. Bir yamada ekleme de varsa sonuna
`--with-additions` gelir. Sonra iki günlükte bu sürümün altındaki satırları oku: sürüm notu İngilizcesinden çıkar.

### 3.3. Denetle

Küçük ve ana sürümlerde hepsi:

```bash
./pantrix check
```

Onun dışında kalanlar `./pantrix uitest`, `./pantrix maestro` ve `./pantrix speed`'dir.

Ufak bir yamada, kod önceki commit'lerde denendiyse, değişikliğin değdiği testler (`./pantrix test ContainerTests` gibi) ve şu
ikisi yeter:

```bash
./pantrix check --read-only
```

```bash
swift test --package-path ai
```

### 3.4. Commit ve push

```bash
git commit -m "[RELEASE][Prepare 1.1.0]" -- CHANGELOG.md CHANGELOG.tr.md Demo README.md README.tr.md ai
```

```bash
git push origin release/release-1.1.0 release/release-1.1.0:main
```

İkinci komut dalı ve `main`'i birlikte gönderir. `main` düz ilerlemiyorsa git geri çevirir. Zorla gönderme: `main`'de dalda olmayan
bir commit var demektir, önce onu dala al.

### 3.5. GitHub'dan dene

Etiketten önceki son kapıdır. Boş bir uygulama kurar, paketi GitHub'dan bu commit'le alır, simülatörde açar ve kaldırır:

```bash
./pantrix release try 1.1.0 --revision $(git rev-parse HEAD)
```

`✔ An app that takes it from GitHub` yazmalı. Uygulamaya bakmak istersen sonuna `--stay` ekle: açık kalır.

### 3.6. Etiketle

**Buradan sonra geri dönüş yok.** Etiket, az önce denenen commit'e atılır:

```bash
git tag 1.1.0 $(git rev-parse HEAD)
```

```bash
git push origin 1.1.0
```

Sürüm artık yayında: uygulamalar `from: "1.1.0"` ile alabilir.

### 3.7. Belgeler ve sürüm sayfası

```bash
./pantrix release documents 1.1.0
```

Kodlama asistanlarının ve sitenin okuduğu dosyayı etiketten yazar: `build/release/pantrix-ui-ios-documents-1.1.0.zip`.

```bash
./pantrix release notes 1.1.0
```

Notu günlükten yazar ve sayfayı açacak komutu verir. O komut budur:

```bash
gh release create 1.1.0 --verify-tag --title "Pantrix UI iOS 1.1.0" --notes-file build/release/notes-1.1.0.md build/release/pantrix-ui-ios-documents-1.1.0.zip
```

`gh`'de birden çok hesap açıksa ve o an seçili olan depoya yazamıyorsa, komutun başına yazabilen hesap gelir:
`GH_TOKEN=$(gh auth token --user <hesap>) gh release create …`

### 3.8. Son bakış

*   `gh release list` yeni sürümü `Latest` diye gösterir.
*   `./pantrix release try 1.1.0`, `--revision` olmadan, paketi bu kez etiketten alır.
*   README'deki rozet yeni numarayı gösterir. Birkaç dakika eskisi görünebilir: rozet ve GitHub onu bir süre saklar.
*   Paketi alan bir uygulama yeni sürüme Xcode'da **File → Packages → Update to Latest Package Versions** ile geçer.

## 4. Bir şey ters giderse

| Ne oldu | Ne yapılır |
| :--- | :--- |
| `prepare`: "has nothing under Unreleased" | Günlükte yeni satır yok, ya da `prepare` bu sürüm için zaten koştu |
| `prepare`: "does not come after" | O numara ya da daha yenisi etiketli; bir sonraki numara seçilir |
| `prepare`: "may break no call" | Yazdığı çağrılar eskisi gibi derlenmiyor: eski hali geri konur, ya da sürüm ana sürüm olur |
| `prepare`: "what is added comes in" | Yamada ekleme var: küçük sürüm seçilir ya da `--with-additions` verilir |
| `prepare` yanlış numarayla koştu | `git restore CHANGELOG.md CHANGELOG.tr.md README.md README.tr.md Demo/Config ai/skills`, sonra doğrusu |
| `try` düştü, etiket daha atılmadı | Düzelt, commit'le, gönder, `try`'ı yeni commit'le yeniden koş. Derlemenin kaydı `build/release/app.log`'da |
| Etiket atıldı, gönderilmedi, commit yanlış | `git tag -d 1.1.0`, sonra doğru commit'e yeniden |
| Etiket gönderildi, sürüm hatalı | Etikete dokunma: düzeltmeyle `1.1.1` çıkar |
| `documents`: "has no tag" | Önce 3.6: belgeler etiketten yazılır |
| `gh release create` 404 ya da yetki hatası verdi | Seçili hesap depoya yazamıyor: 3.7'deki `GH_TOKEN`'lı hali |
| Sayfa, belge dosyası olmadan açıldı | `gh release upload 1.1.0 build/release/pantrix-ui-ios-documents-1.1.0.zip` |
| Sayfa açıldı ama "Latest" eskisinde | `gh release edit 1.1.0 --latest` |

## 5. Kısa hali

Dal hazırsa ve değişikliklerin hepsi içindeyse:

1.  `./pantrix release prepare 1.1.0`, iki günlüğü oku
2.  `./pantrix check`, ufak bir yamada 3.3'teki kısa hali
3.  `[RELEASE][Prepare 1.1.0]` commit'i, dal ve `main` push'u
4.  `./pantrix release try 1.1.0 --revision $(git rev-parse HEAD)`
5.  `git tag 1.1.0`, `git push origin 1.1.0`
6.  `./pantrix release documents 1.1.0`, `./pantrix release notes 1.1.0`
7.  `gh release create …`
8.  `gh release list`
