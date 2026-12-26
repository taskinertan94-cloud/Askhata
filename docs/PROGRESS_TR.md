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
