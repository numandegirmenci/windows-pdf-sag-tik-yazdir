# Windows'ta PDF'lere Sağ Tıkla → Yazdır

PDF dosyaları **Vivaldi ile açılmaya devam ederken** Windows Dosya Gezgini'ndeki sağ tık menüsüne iki yazdırma komutu ekleyen küçük ve ücretsiz PowerShell aracı.

- **Yazdır:** Dosyayı doğrudan varsayılan yazıcıya gönderir; A4 kağıt boyutu, orantılı sayfaya sığdırma ve ortalama istenir; önizleme göstermez.
- **Yazdır (Yazıcı Seç):** SumatraPDF'nin yazdırma penceresini açar. Bu seçenekte kağıt boyutu ve ölçek kullanıcı tarafından kontrol edilir.
- PDF'nin varsayılan uygulamasını değiştirmez.
- Kayıt defteri değişiklikleri yalnızca oturum açmış **kullanıcının hesabında (HKCU)** yapılır; çoğu ortamda yönetici izni gerekmez.
- **KALDIR.ps1** ile bu aracın eklediği iki komut geri alınabilir.

## Gerekenler

- Windows 10 veya 11 ve Windows PowerShell 5.1+.
- [SumatraPDF Portable](https://www.sumatrapdfreader.org/download-free-pdf-viewer) (bu projeye dahil değildir). PDF içindeki baskı tercihlerini yok saymak için bu seçeneği destekleyen 3.7 veya daha yeni sürüm önerilir.
- Kurum bilgisayarlarında kuruluşun güvenlik ve yazılım politikalarına uyulmalıdır.

## Kurulum

1. Depoyu ZIP olarak indirip klasöre çıkar.
2. SumatraPDF'nin **taşınabilir** `.exe` dosyasını kalıcı bir klasöre yerleştir. Dosyayı sonradan taşırsan yazdırma menüsü çalışmayabilir.
3. PowerShell'i normal kullanıcı olarak aç ve projenin klasörüne geç.
4. `./KUR.ps1` komutunu çalıştır. Pencere açılınca **SumatraPDF.exe** dosyasını seç.
5. Bir PDF'ye sağ tıkla; Windows 11'de gerekirse **Diğer seçenekleri göster** menüsüne bak.

PowerShell betik çalıştırmayı engelliyorsa kurumun güvenlik politikasını aşmak yerine BT ekibinden izin isteyin.

## Mevcut kurulumu güncelleme

Güncel `KUR.ps1` dosyasını tekrar çalıştırıp SumatraPDF uygulamasını seçin. Eski kurulumun bu araca ait iki menüsü yerinde güncellenir; önce kaldırmanız gerekmez. Eski `PDFDirectPrint` ve `PDFPrintDialog` kayıtları tanınan SumatraPDF yazdırma komutlarıyla eşleşirse bunların kaldırılması için ayrı ayrı onay istenir. Başka araçlara ait menüler değiştirilmez.

## A4 yazdırma

Doğrudan yazdırma komutu `-print-settings "fit,center,paper=A4,ignore-pdf-print-settings"` kullanır. Sayfalar büyütülerek veya küçültülerek yazdırılabilir alana orantılı biçimde sığdırılır; A4 kağıt ve ortalama talep edilir. PDF dosyası değiştirilmez. Yazıcının A4 desteklemesi ve sürücünün bu ayarı uygulaması gerekir; fiziksel çıktı garanti edilemez. Yazıcı seçim penceresinde A4 ve sayfaya sığdırma elle kontrol edilmelidir. [SumatraPDF komut satırı seçenekleri](https://www.sumatrapdfreader.org/docs/Command-line-arguments).

## Kaldırma

PowerShell'de bu klasördeyken `./KALDIR.ps1` komutunu çalıştır. Yalnızca bu araç tarafından oluşturulmuş, işaretlenmiş iki bağlam menüsü girdisi kaldırılır.

## Önemli notlar

- Birden fazla PDF seçildiğinde yazdırma komutu birden fazla kez çalışabilir. Önce 1–2 **önemsiz** PDF ile dene.
- Windows çok sayıda dosya seçildiğinde bazı sağ tık menülerini gizleyebilir (varsayılan eşik 15). Bu araç o Windows sınırını değiştirmez.
- **Doğrudan yazdırma** varsayılan yazıcıya gönderir; yanlış yazıcı seçiliyse yanlış yerde çıktı alınabilir.
- Bu proje SumatraPDF ile ilişkili değildir; SumatraPDF uygulamasını veya başka bir üçüncü tarafın dosyalarını dağıtmaz.
- Microsoft PowerShell üzerinden kayıt defteri değişikliği yapar: `HKCU\Software\Classes\SystemFileAssociations\.pdf\shell`.

## Lisans

MIT Lisansı. [LICENSE](LICENSE) dosyasına bakın.
