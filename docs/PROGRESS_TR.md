# İlerleme günlüğü
## 2026-12-25
- ashkara-godot dalındaki godot/project.godot okundu; GL compatibility, 960x440, main.tscn doğrulandı.
- ashkara-integrated dalı oluşturuldu; ana yayın değiştirilmedi.
- Tasarım ve kabul kriterleri: 34f14f6e304c489b3523ccedf1343640ee79a8d1.
- Henüz derleme, gerçek model, animasyon veya cihaz testi yapılmadı.
- Sonraki bağımsız paketler: mevcut sahne ve kod analizi; ücretsiz varlık lisans envanteri; CI doğrulama; karakter ve çevre prototipleri.
- Kullanıcı müdahalesi: şu anda istenmiyor. Native imzalama ve gerçek cihaz testi ileride değerlendirilecek.

## 2026-12-25 21:49 UTC
- main.tscn ve main.gd incelendi. Mevcut sahne gerçek GLB yoksa geometrik karakter ve çevre kullanıyor; düşman seviyesi oyuncuya bağlı, sabit bölgeler henüz yok.
- 3393ef54c372cf0352da5bfa442f322d4864cd17: gerçek model ekleme sonucu, animasyon klip sayısı, eksik/geçersiz model ve çevre sınır hatası için tekilleştirilmiş ASHKARA_ASSET logları eklendi; mesh içermeyen karakter sahnesi reddediliyor.
- Statik değişiklik hedefleri kaynakta eşleşti; GitHub yazma başarılı. Godot derleme ve çalışma zamanı logları henüz doğrulanmadı. Gerçek iPhone testi yok. Ana yayın korunuyor.
- Sonraki paket: sabit seviye bölgeleri, lisanslı varlıkların gerçek entegrasyonu ve ayrı dal CI testi.

## 2026-12-25 22:49 UTC
- dd0abbbcf7a1f7a8d537214b56eab14e84e03ca0: düşman seviyesi artık oyuncu seviyesine değil doğduğu z koordinatına bağlı; 1–10 sınırı, sabit maksimum HP, seviyeye bağlı hasar ve XP, 99 oyuncu seviye sınırı eklendi. Etiket ve hedef barı düşmanın gerçek değerini gösterir. Bu geçici koordinat kuralıdır; on doğal alt bölgenin ve bossun tamamlandığı anlamına gelmez.
- Sekiz kaynak değişikliği tekil eşleşme kontrolünden geçti; commit başarılı. Derleme, çalışma zamanı ve gerçek iPhone testi henüz yok. Ana yayın değiştirilmedi.
- Sonraki paket: gerçek varlık entegrasyonu, sabit bölge doğum noktaları ve ayrı dal testleri.

## 2026-12-26 02:49 UTC
- 705ced30f3196bac3e525e2b80a7a1bc2a53e9aa: on sabit doğum bölgesi, bölgeye bağlı tür ve seviye, ön Ulu Kurt karşılaşması (1.8 ölçek, 4 kat HP). Mevcut 100x100 alan sınırlarında geçici merkezler; doğal arazi ve tekil boss henüz tamamlanmadı. Dört kaynak değişikliği tekil eşleşme kontrolünden geçti; derleme ve cihaz testi yapılmadı. Eksik gerçek modeller için mevcut fallback sürüyor, başarı sayılmıyor. Ana yayın korunuyor.

## 2026-12-26 03:49 UTC
- d260a9089e5594e59407ed6b377e53387978cbeb: Ulu Kurt aynı anda tek doğumla sınırlandı, düşmanlara doğum noktası ve 10 birim geri dönüş davranışı eklendi, şehirde düşman saldırı ve hasarı engellendi. Beş kaynak değişikliği tekil eşleşme kontrolünden geçti; GitHub yazma başarılı. Çalışma zamanı davranışı ve derleme henüz test edilmedi; gerçek iPhone testi yok. Ana yayın değiştirilmedi. Gerçek modeller ve doğal arazi hâlâ eksik; sonraki bağımsız paketler devam etmeli.

## 2026-12-26 05:49 UTC
- de2cb948cd0b1001d067a3bb62b482cafa482853: hançer/yay seçimi eski kayıtlarla uyumlu şekilde saklanıyor, açılışta düğme ve silah görselleri eşitleniyor; demirci yükseltmesi kayıt yüklemesinde 0–20 aralığına sınırlanıyor. Büyü mevcut ayrı yetenek olarak korunuyor. Dört tekil kaynak eşleşmesi kontrol edildi, GitHub yazma başarılı. Derleme ve cihaz testi yok.
- Godot 4.4 web teknik referansı: https://docs.godotengine.org/en/4.4/tutorials/export/exporting_for_web.html — Compatibility ve tek iş parçacıklı web hedefi korunmalı. Safari performansı ve kalıcı çevrimdışı depolama doğrulanmadan 4–6 GB teslim sözü verilmez. Native iOS için macOS/Xcode gerekliliği: https://docs.godotengine.org/en/latest/tutorials/export/exporting_for_ios.html . Ana yayın değiştirilmedi. Gerçek modeller ve doğal arazi henüz doğrulanmadı.

## 2026-12-26
- main.tscn ve main.gd incelendi. Mevcut sahne 100x100 düz zemin, on düşman bölgesi, iki silah modu ve ayrı GÖK yeteneği, şehir geçişi ve JSON kayıt içeriyor. Gerçek GLB yoksa geometrik fallback kullanılıyor; gerçekçilik doğrulanmış değil.
- 3d42cc1f003319bffe4299abbb20718294155d1e: mevcut spawn merkezleri tek fonksiyona taşındı; on onaylı bölge adı ve konuma göre HUD etiketi eklendi. Bu harita geometrisinin tamamlandığı anlamına gelmez.
- Kaynak incelemesi yapıldı; Godot derleme ve iPhone testi yapılmadı. Ana yayın değişmedi. Sonraki iş: gerçek varlık lisansları, arazi ve geçiş doğrulaması.

## 2026-12-26 07:49 UTC
- 8715c7008424cf82a9b845b79764ed10162dec11: eski kayıtların seviyesi 1–99 aralığına alındı, birden fazla seviye atlamaya yetecek XP işleniyor ve 99. seviyede XP sınırlandırılıyor. İki tekil kaynak eşleşmesi kontrol edildi; GitHub yazma başarılı. Derleme, gerçek model ve iPhone testi henüz doğrulanmadı. Ana yayın değişmedi.

## 2026-12-26 — animasyon ve varlık denetimi
- main.tscn ve main.gd okundu. Mevcut sahne dinamik Node3D; on bölge merkezi ve Ötüken mevcut, ancak gerçek model yüklenmediğinde geometrik yedek kullanılıyor.
- fde8d6d23e47f50bc14745a7f88523e22d0f0cb2: büyü için ayrı animasyon araması (spell/cast/magic), karakter ve düşman yedeklerinin açık loglanması. Mevcut kayıt formatı ve yayın dalı değiştirilmedi.
- CC0 aday: https://godotengine.org/asset-library/asset/3690 rigli erkek temel mesh; zırh ve animasyon gerektirir, final model değildir. https://godotengine.org/asset-library/asset/5235 animasyonlu fakat Godot 4.6+ gerektirir, mevcut 4.4.1 motoruna doğrudan eklenmez. https://godotengine.org/asset-library/asset/2129 stilize olduğundan gerçekçi final hedefini karşılamaz. İndirme ve entegrasyon doğrulanmadı.
- Derleme ve iPhone testi yapılmadı; kod değişikliği çalışma zamanı doğrulaması bekliyor. Sonraki paket: gerçek GLB dosyası, rig ve animasyon klip denetimi; doğal harita geçişleri.

## 2026-12-26 10:49 UTC
- 15c1715cb9626bc1d715f34ca9f4dba656f10606: şehirde büyü kullanımı bekleme süresini tüketmez; atılma dünya sınırlarında kalır; şehirde ölüm halinde doğum konumu şehir içinde tutulur. Üç tekil kaynak eşleşmesi kontrol edildi, commit başarılı. Godot derleme ve çalışma zamanı testi yapılmadı; gerçek iPhone testi yok. Gerçek GLB ve doğal arazi doğrulaması bekliyor. Bu çalışmada yayın dosyalarına dokunulmadı.

## 2026-12-26 11:49 UTC
- 146c7143eced9073a545c4c5ab5aafd75c0f7e45: düşman takip konumu doğum merkezinden 10 birimle sınırlandı, sınırda geri dönüş tetikleniyor. Kaynak eşleşmesi ve commit doğrulandı; çalışma zamanı testi yok. Gerçek GLB ve doğal arazi doğrulanmadı. Bu çalışma yayın workflow'una dokunmadı. iPhone testi yok.

## 2026-12-26 12:49 UTC — kayıt dayanıklılığı
- c7ad195b7f644a604476af221179b103eb3768f8: mevcut JSON alanları korunarak geçici dosyaya yazma, JSON doğrulama, önceki geçerli kaydı yedekleme ve ana kayıt okunamazsa yedekten açma eklendi. Yazma/yeniden adlandırma hataları loglanıyor. İki tekil kaynak eşleşmesi kontrol edildi; commit başarılı.
- Godot 4.4 komut satırı referansı incelendi: https://docs.godotengine.org/en/4.4/tutorials/editor/command_line_tutorial.html . Derleme, kayıt kurtarma çalışma zamanı ve Safari IndexedDB kalıcılığı henüz test edilmedi; gerçek iPhone testi yok. Bu çalışma ana yayın workflow'una dokunmadı. Gerçek model ve doğal arazi doğrulaması bekliyor.

## 2026-12-26 13:49 UTC
- 652772aed9f68f78fc67c6a553ebb7ea139eb29b: şehir/orman geçişinde kararma boyunca işlem ve yeni dokunma kilidi korunuyor; kamera açılmadan yeni konuma taşınıyor; geçiş sonunda dokunma durumları sıfırlanıyor ve ASHKARA_REGION logu yazılıyor. Dört tekil kaynak eşleşmesi kontrol edildi; GitHub yazma başarılı. Çalışma zamanı, derleme, canlı yayın ve gerçek iPhone testi yapılmadı. Ana yayın değiştirilmedi. Gerçek model ve doğal arazi doğrulaması bekliyor. Sonraki iş: geçişte bekleyen mermi/yetenek etkileri ve gerçek varlık entegrasyonu.

## 2026-12-26 14:49 UTC
- 3e7ec377d097817c34d9fbfe8fada28f7858a417: düşman geri dönüşü doğum noktasına ulaşana kadar sürüyor; takip menzili dışına çıkıldığında dönüş başlıyor ve dönüş sırasında yeni saldırı başlatılmıyor. Önceki sınırda ileri-geri salınım ihtimali kaynak incelemesinde belirlendi. İki tekil kaynak eşleşmesi kontrol edildi, commit başarılı. Godot derleme ve çalışma zamanı testi yapılmadı; gerçek iPhone testi yok. Ana yayın bu çalışmada değiştirilmedi. Gerçekçi model ve doğal arazi doğrulaması hâlâ bekliyor.

## 2026-12-26 15:49 UTC
- 54cf1b590c322fc29565fb2e59d872c4b9b662f0: saldırı geri itmesi düşmanın 10 birimlik doğum alanıyla sınırlandı; altın ödülü düşman seviyesine göre 5–14, 10. seviye boss cevheri 2 olarak ayarlandı. İki tekil kaynak eşleşmesi kontrol edildi, GitHub yazma başarılı. Ekonomi değerleri geçici denge kararıdır. Derleme, gerçek model ve iPhone testi yapılmadı; ana yayın değiştirilmedi. Gerçekçi varlık entegrasyonu ve doğal arazi açık işlerdir.

## 2026-12-26 17:49 UTC
- b789118ee6c9ee7e11f59b8244f250c45fd2eb3a: çevre GLB sınır hesabı kök MeshInstance3D nesnelerini de kapsıyor; boş mesh ve Node3D olmayan ara düğümler güvenli işleniyor. Kaynak geri okuma kontrolü: başarılı. Bu gerçek varlık entegrasyonu veya çalışma zamanı testi değildir.
- Ana yayın değiştirilmedi. Godot derleme, gerçek model yükleme ve iPhone testi henüz doğrulanmadı. Sonraki paket: lisanslı gerçek GLB ve animasyon doğrulaması, doğal arazi.
