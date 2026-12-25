## PantrixGanttChart

> A Gantt chart: the tasks of a plan, a row each, every one a bar from the moment it starts to the moment it ends along one axis of time. It shows what runs when, what overlaps, and how far each task is.
Bir Gantt grafiği: bir planın görevleri, her biri bir satırda, her biri tek bir zaman ekseni boyunca başladığı andan bittiği ana uzanan bir çubuk. Neyin ne zaman yürüdüğünü, nelerin üst üste geldiğini ve her görevin ne kadar ilerlediğini gösterir.

> The chart is given its `tasks`, in the order of their rows. Time runs from the start of the first task to the end of the last, along the chart, and its axis is marked at round moments, days, weeks, months, as many as have room, with a line up the rows at each. The tasks' names stand in a column where lines start, no wider than two fifths of the chart; a name too long for it is cut short, and the tooltip and a screen reader have it whole.
Grafiğe `tasks`, satırlarının sırasıyla verilir. Zaman, ilk görevin başından son görevin sonuna, grafik boyunca uzanır; ekseni yuvarlak anlara (gün, hafta, ay), yeri olduğu kadarına işaretlenir ve her işarette satırların içinden bir çizgi geçer. Görevlerin adları satırların başladığı yanda, grafiğin beşte ikisinden geniş olmayan bir kolonda durur; kolona sığmayan ad kısaltılır, tooltip ve ekran okuyucu onu tam söyler.

> A task that says how much of it is done has that much of its bar in full colour and the rest fainter. A task that ends when it starts is a milestone, a diamond at its moment. Where `today` is given and lies in the chart's time, a line is drawn over the bars at it, and the word for today is written over it, on a line of its own over the rows.
Ne kadarının bittiğini söyleyen görevin çubuğunun o kadarı tam renkte, gerisi soluk çizilir. Başladığı anda biten görev bir kilometre taşıdır: anında duran bir baklava. `today` verilirse ve grafiğin zamanının içindeyse, o anda çubukların üstünden bir çizgi geçer ve üstüne, satırların üstündeki kendi satırına "Bugün" yazılır.

> Tasks that name a `group` stand together under a row of the group's own, whose bar runs from the earliest of them to the latest, with a point down at each end. Tasks that name a `row` share it, side by side along its time; those whose times overlap stand one under another. A task that names others in `after` follows them: an arrow leads from where each ends to where it starts. With `weekends` the Saturdays and Sundays are shaded faint under all, where a day is wide enough to show.
Bir `group` söyleyen görevler grubun kendi satırının altında birlikte durur; o satırın çubuğu görevlerin en erkeninden en geçine uzanır ve iki ucu aşağı sivrilir. Bir `row` söyleyen görevler o satırı paylaşır, zamanda yan yana; zamanları çakışanlar alt alta durur. `after`'da başka görevleri söyleyen görev onların ardından gelir: her birinin bittiği yerden bu görevin başladığı yere bir ok çizilir. `weekends` ile cumartesiler ve pazarlar, bir gün görünecek kadar genişse, her şeyin altında soluk boyanır.

> Moments are read by the screen's clock (`pantrixClock`) and written in the theme's language, unless `time` says otherwise. The chart takes no clock of its own: the moment it is read at is the caller's to give.
Anlar ekranın saatiyle (`pantrixClock`) okunur ve temanın diliyle yazılır; `time` başka söylemedikçe. Grafiğin kendi saati yoktur: okunduğu anı çağıran verir.

> A pointer over a task's row points at it, its name's part of the row too; a finger does by a tap, and a tap on the task it points at lets go of it. With the keyboard the chart is one stop: the arrows up and down go from task to task, Home and End to the first and the last, and Escape lets go. The task's bar is ringed. A press, Return or the space bar on it calls `onSelect`.
Bir görevin satırının üstündeki imleç, satırın adın durduğu kısmında da, onu gösterir; parmak dokunarak gösterir, gösterdiği göreve yeniden dokununca onu bırakır. Klavyede grafik tek bir duraktır: yukarı ve aşağı oklar görevden göreve gider, Home ve End ilkine ve sonuncusuna gider, Escape bırakır. Görevin çubuğu halkalanır. Üstünde bir basış, Return ya da boşluk tuşu `onSelect`'i çağırır.

> To a screen reader the chart is its `accessibilityLabel`, and where the line at `today` is drawn, the word for today and its day; then each task with its group and its row where it has them, its name, when it starts and ends, and how much of it is done. Looked at closer, the chart says which part of it is in view, and what is out of view is not read.
Ekran okuyucu için grafik önce `accessibilityLabel`'ıdır, `today`'deki çizgi çiziliyorsa ardından "Bugün" ve günü; sonra her görev: varsa grubu ve satırı, adı, ne zaman başlayıp bittiği ve ne kadarının bittiği. Yakından bakılan grafik hangi kısmının göründüğünü söyler; görünmeyen okunmaz.

> The chart fills the room it is given. In a page that scrolls, which gives it no height, it is as tall as its rows need: thirty-two points a lane, a group's header among them, under them a line of writing for the marks of time, and over them one for the word for today where it is written.
Grafik kendisine verilen yeri doldurur. Ona yükseklik vermeyen, kayan bir sayfada satırlarının gerektirdiği kadar yüksektir: grup başlıkları da içinde, satır başına otuz iki punto; altlarında zamanın işaretleri için bir satır yazı, "Bugün" yazılıyorsa üstlerinde onun için bir satır daha.

### accessibilityLabel

> What the chart shows, in a few words, for a screen reader. Left out, the chart is announced by the names of its tasks.
Grafiğin ne gösterdiği, birkaç sözcükle, ekran okuyucu için. Verilmezse grafik, görevlerinin adlarıyla duyurulur.

### names

> Whether the tasks' names are written beside their rows. Without them the bars have the whole width, and the names stay in the tooltip and for a screen reader.
Görevlerin adlarının satırlarının yanına yazılıp yazılmadığı. Adlar olmadan çubuklar bütün genişliği alır; adlar tooltip'te ve ekran okuyucuda kalır.

### onSelect

> Called with the task that is pressed: its key is its `series` and its `x`, its name its `name` and its `label`, its `value` how many days it takes, and its `text` when it starts and ends.
Basılan görevle çağrılır: anahtarı `series`'inde ve `x`'inde, adı `name`'inde ve `label`'ında, kaç gün sürdüğü `value`'sunda, ne zaman başlayıp bittiği `text`'indedir.

### state

> What the reader points at, and the part in view: the chart's own where none is given. A task is pointed at by a selection whose `x` is its key.
Okuyucunun gösterdiği yer ve görünen kısım; verilmezse grafiğin kendisininki. Bir görev, `x`'i onun anahtarı olan bir seçimle gösterilir.

### style

> This chart's own changes to the theme's `PantrixChartStyle`. A bar's corners are as round as `barRadius` says, and the lines at the marks of time as wide as `gridWidth`.
Bu grafiğin, temanın `PantrixChartStyle`'ında yaptığı değişiklikler. Bir çubuğun köşeleri `barRadius`'un söylediği kadar yuvarlak, zamanın işaretlerindeki çizgiler `gridWidth` kadar kalındır.

### tagKey

> The chart's automation key: the chart is `Gantt_<tagKey>`, and inside it are its rows together `Plot`, a task `Task_<number>`, counted from one, and the tooltip `Tooltip`.
Grafiğin otomasyon anahtarı: grafik `Gantt_<tagKey>` olur; içinde satırların tamamı `Plot`, bir görev, birden sayılarak `Task_<number>`, tooltip `Tooltip` olur.

### tasks

> The tasks, in the order of their rows. Their keys tell them apart.
Görevler, satırlarının sırasıyla. Anahtarları onları birbirinden ayırır.

### time

> How the chart's moments are written and by which clock. Left out, in the theme's language and by the screen's clock.
Grafiğin anlarının nasıl yazıldığı ve hangi saatle okunduğu. Verilmezse temanın diliyle yazılır, ekranın saatiyle okunur.

### today

> The moment the chart is read at: a line is drawn at it where it lies between the start of the first task and the end of the last. Nil draws none.
Grafiğin okunduğu an: ilk görevin başıyla son görevin sonu arasındaysa orada bir çizgi çizilir. Nil verilirse çizgi çizilmez.

### tooltip

> What is shown for the task that is pointed at: its group and its row as the heading, where it has them, and under it its name, when it starts and ends, and how much of it is done. `shared`, `crosshair` and `format` are not read. Nil shows none.
Gösterilen görev için ne yazıldığı: varsa başlık olarak grubu ve satırı, altında adı, ne zaman başlayıp bittiği ve ne kadarının bittiği. `shared`, `crosshair` ve `format` okunmaz. Nil verilirse tooltip gösterilmez.

### weekends

> Whether the Saturdays and Sundays of the chart's time, by its clock, are shaded. None are where a day is narrower than two points.
Grafiğin zamanındaki cumartesilerin ve pazarların, grafiğin saatine göre, boyanıp boyanmadığı. Bir gün iki puntodan darsa hiçbiri boyanmaz.

### zoom

> What lets the reader look closer at a part of the chart's time, and move along the rest. The arrows bring the task they go to into view, what lies past the part in view is cut off at the time's two ends, and the names stay. A Gantt chart has no navigator: its `navigator` is not read, nor is its `fitValues`. Nil shows all the chart's time and no more.
Okuyucunun grafiğin zamanının bir kısmına yakından bakmasını ve gerisi boyunca ilerlemesini sağlayan yakınlaştırma. Oklar gittikleri görevi görünüme getirir; görünen kısmın dışında kalan, zamanın iki ucunda kesilir, adlar yerinde kalır. Gantt grafiğinin gezgin şeridi yoktur: `navigator`'ı okunmaz, `fitValues`'u da. Nil verilirse grafik bütün zamanını gösterir, yakınlaştırılmaz.

## PantrixGanttTask

> One task of a Gantt chart: something that takes from a moment to another, and how much of it is done.
Bir Gantt grafiğinin bir görevi: bir andan bir ana süren bir şey ve ne kadarının bittiği.

### after

> The keys of the tasks this one follows.
Bu görevin ardından geldiği görevlerin anahtarları.

### color

> The colour the task is drawn in, or nil for the first of the chart's colours.
Görevin çizildiği renk; grafiğin renklerinin ilki için nil.

### end

> The moment it ends.
Bittiği an.

### group

> The name of the group the task lies in, or nil for none.
Görevin içinde durduğu grubun adı; hiçbiri için nil.

### key

> What tells the task from the others of its chart.
Görevi grafiğinin ötekilerinden ayıran şey.

### name

> What the task is called.
Görevin adı.

### pattern

> The texture the task is drawn with besides its colour, or nil for the chart's way.
Görevin renginin yanında çizildiği desen; grafiğin seçtiği için nil.

### progress

> How much of the task is done, from nought to one, or nil where nothing says.
Görevin ne kadarının bittiği, sıfırdan bire; bunu söyleyen bir şey yoksa nil.

### row

> The name of the row the task stands in, or nil for one of its own.
Görevin durduğu satırın adı; kendi satırı için nil.

### start

> The moment the task starts.
Görevin başladığı an.

### key

> What tells the task from the others of its chart, and stays the same while its moments change: what a selection names, and what an event reports. Written as a test tag's key is, in small letters and digits.
Görevi grafiğinin ötekilerinden ayıran ve anları değişirken aynı kalan şey: bir seçimin söylediği, bir olayın bildirdiği anahtar. Bir test etiketinin anahtarı gibi, küçük harflerle ve rakamlarla yazılır.

### end

> The moment it ends: for a task that takes the whole of its last day, the midnight after it. A task that ends when it starts is a moment, a milestone, and is drawn as a diamond. One that ends before it starts is taken the other way about.
Bittiği an: son gününün tamamını alan bir görev için o günden sonraki gece yarısı. Başladığı anda biten görev bir andır, bir kilometre taşıdır ve bir baklava olarak çizilir. Başlamadan önce biten görev tersinden alınır.

### progress

> How much of the task is done, from nought to one: that much of its bar, from where it starts, is drawn in full colour and the rest fainter. Left out, the whole bar is in full colour and nothing is said of how far it is.
Görevin ne kadarının bittiği, sıfırdan bire: çubuğunun başladığı yerden o kadarı tam renkte, gerisi soluk çizilir. Verilmezse çubuğun tamamı tam renktedir ve görevin ne kadar ilerlediği söylenmez.

### color

> The colour the task is drawn in. Left out, it is the first of the chart's colours: the tasks of a chart are one series, and a colour of its own is what sets a task or a group of them apart.
Görevin çizildiği renk. Verilmezse grafiğin renklerinin ilkidir: bir grafiğin görevleri tek bir seridir, bir görevi ya da bir grubunu ötekilerden ayıran da kendi rengidir.

### pattern

> The texture the task is drawn with besides its colour. Left out, none, and where the chart's patterns are on (`PantrixChartStyle.patterns`), the turn of its colour among the colours of the chart's tasks: a group set apart by a colour is set apart by a texture too.
Görevin renginin yanında çizildiği desen. Verilmezse deseni yoktur; grafiğin desenleri açıksa (`PantrixChartStyle.patterns`) renginin, grafiğin görevlerinin renkleri arasındaki sırasına düşeni alır: bir renkle ayrılan grup bir desenle de ayrılır.

### after

> The keys of the tasks this one follows: each is drawn with an arrow from where it ends to where this one starts. Tasks that follow one another round are refused.
Bu görevin ardından geldiği görevlerin anahtarları: her birinin bittiği yerden bu görevin başladığı yere bir ok çizilir. Birbirinin ardından halka olup dönen görevler kabul edilmez.

### group

> The name of the group the task lies in. The tasks that name the same group stand together under a row of the group's own, in the place of the first of them, with a bar from the start of the earliest of them to the end of the latest.
Görevin içinde durduğu grubun adı. Aynı grubu söyleyen görevler, ilkinin yerinde, grubun kendi satırının altında birlikte durur; o satırda en erkeninin başından en geçinin sonuna bir çubuk vardır.

### row

> The name of the row the task stands in. The tasks that name the same row share it, side by side along its time, and the row is called by it: a person's tasks in a row of their own. Those whose times overlap stand one under another in it. Left out, the task has a row of its own, called by the task's name.
Görevin durduğu satırın adı. Aynı satırı söyleyen görevler onu paylaşır, zamanda yan yana, ve satır o adla anılır: bir kişinin görevleri kendi satırında. Zamanları çakışanlar satırın içinde alt alta durur. Verilmezse görevin kendi satırı vardır ve görevin adıyla anılır.

### name

> What the task is called: beside its row, in the tooltip and to a screen reader.
Görevin adı: satırının yanında, tooltip'te ve ekran okuyucuya.
