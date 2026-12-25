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
