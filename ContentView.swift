import SwiftUI // SwiftUI arayüz bileşenleri için
import WebKit  // WKWebView tarayıcı bileşeni için

struct ContentView: View { // Ana ekran görünümü
    // Kendi site adresini buraya tam olarak (örnek: https://seninsiten.com) yaz
    private let urlString = "https://haxbeysoftware.alwaysdata.net/" // Yüklenecek web adresi metni

    @State private var isLoading = true // Sayfanın yüklenip yüklenmediğini tutar
    @State private var errorMessage: String? = nil // Yükleme hatası oluşursa mesajı saklar
    @State private var reloadTrigger = UUID() // Tekrar Dene butonuna basınca sayfayı yeniden tetikler

    private var targetURL: URL? { // Metni güvenli şekilde URL'e çevirir
        URL(string: urlString) // Geçersiz bir metinse nil döndürür (uygulamanın çökmesini önler)
    }

    var body: some View { // Ekran yerleşimi
        let darkBg = Color(red: 0.04, green: 0.04, blue: 0.05) // Koyu arka plan rengi

        ZStack { // Katmanları üst üste yerleştirir
            darkBg // Tüm ekranı kaplayan koyu arka plan
                .ignoresSafeArea() // Çentik ve alt çubuk dahil tüm alanı doldurur

            if let url = targetURL { // URL geçerliyse WebView'i gösterir
                WebViewBox(
                    url: url, // Hedef URL
                    reloadTrigger: reloadTrigger, // Yenileme tetikleyicisi
                    isLoading: $isLoading, // Yükleme durumu bağlantısı
                    errorMessage: $errorMessage // Hata mesajı bağlantısı
                )
                .ignoresSafeArea() // Kenarlara kadar tam ekran yayar
            } else { // URL hatalıysa kullanıcıya bilgi verir
                VStack(spacing: 12) { // Dikey bilgi kutusu
                    Text("Geçersiz URL") // Başlık
                        .font(.headline) // Kalın yazı tipi
                        .foregroundColor(.white) // Beyaz metin
                    Text("Lütfen ContentView.swift içindeki urlString değerini kontrol et.") // Açıklama
                        .font(.subheadline) // Alt başlık boyutu
                        .foregroundColor(.gray) // Gri metin
                        .multilineTextAlignment(.center) // Ortalanmış metin
                }
                .padding() // Kenar boşluğu
            }

            if isLoading && errorMessage == nil { // Sayfa yüklenirken ve hata yoksa gösterilir
                ProgressView() // Dönme göstergesi
                    .progressViewStyle(CircularProgressViewStyle(tint: .white)) // Beyaz renkli gösterge
                    .scaleEffect(1.3) // Biraz daha belirgin boyut
            }

            if let errorMessage = errorMessage { // Hata varsa kullanıcıya hata ve tekrar deneme sunar
                VStack(spacing: 14) { // Dikey hata kutusu
                    Text("Sayfa Yüklenemedi") // Hata başlığı
                        .font(.headline) // Kalın yazı
                        .foregroundColor(.white) // Beyaz renk
                    Text(errorMessage) // Sistemden gelen hata açıklaması
                        .font(.footnote) // Küçük yazı
                        .foregroundColor(.gray) // Gri renk
                        .multilineTextAlignment(.center) // Ortala
                    Button("Tekrar Dene") { // Yeniden yükleme butonu
                        self.errorMessage = nil // Eski hatayı temizler
                        self.isLoading = true // Yükleme durumunu açar
                        self.reloadTrigger = UUID() // WebView'i yeniden yüklemeye zorlar
                    }
                    .buttonStyle(.borderedProminent) // Belirgin buton stili
                }
                .padding(24) // İç boşluk
            }
        }
        .background(darkBg) // Dış arka planı koyu sabitler
        .ignoresSafeArea() // Dış alanı da tam ekran yapar
    }
}

struct WebViewBox: UIViewRepresentable { // WKWebView'i SwiftUI'a bağlayan yapı
    let url: URL // Açılacak adres
    let reloadTrigger: UUID // Yenileme tetikleyicisi
    @Binding var isLoading: Bool // Yükleme durumunu ContentView ile paylaşır
    @Binding var errorMessage: String? // Hata mesajını ContentView ile paylaşır

    func makeCoordinator() -> Coordinator { // WebView olaylarını (yükleme/hata) dinleyecek koordinatör
        Coordinator(self) // Koordinatör örneği oluşturur
    }

    func makeUIView(context: Context) -> WKWebView { // WKWebView'i oluşturur
        let config = WKWebViewConfiguration() // Tarayıcı yapılandırması
        config.allowsInlineMediaPlayback = true // Medyaların sayfa içinde oynatılmasına izin verir

        let webView = WKWebView(frame: .zero, configuration: config) // WebView nesnesi
        let darkColor = UIColor(red: 0.04, green: 0.04, blue: 0.05, alpha: 1.0) // Koyu tema rengi

        webView.navigationDelegate = context.coordinator // Yükleme başladı/bitti/hata verdi olaylarını bağlar
        webView.backgroundColor = darkColor // Arka planı koyu yapar
        webView.isOpaque = false // Varsayılan beyaz katmanı kapatır
        webView.scrollView.backgroundColor = darkColor // Kaydırma alanını koyu yapar
        webView.scrollView.contentInsetAdjustmentBehavior = .never // Otomatik boşluk ayarını kapatır

        // Üstteki saat/şarj çubuğu ile header çakışmasın diye üstten boşluk bırakır
        let topInset: CGFloat = 54 // Gerektiğinde 48 - 60 arası değiştirilebilir
        webView.scrollView.contentInset = UIEdgeInsets(top: topInset, left: 0, bottom: 0, right: 0) // İçerik üst payı
        webView.scrollView.scrollIndicatorInsets = UIEdgeInsets(top: topInset, left: 0, bottom: 0, right: 0) // Kaydırma çubuğu üst payı

        return webView // Hazırlanan WebView'i döndürür
    }

    func updateUIView(_ uiView: WKWebView, context: Context) { // Durum değiştiğinde çalışır
        // İlk yüklemede, URL değiştiğinde veya Tekrar Dene'ye basıldığında sayfayı yükler
        if uiView.url != url || context.coordinator.lastTrigger != reloadTrigger {
            context.coordinator.lastTrigger = reloadTrigger // Tetikleyiciyi günceller
            DispatchQueue.main.async { // SwiftUI state güncellemelerini ana iş parçacığında güvenli yapar
                self.errorMessage = nil // Önceki hatayı sıfırlar
                self.isLoading = true // Yükleniyor göstergesini açar
            }
            uiView.load(URLRequest(url: url)) // Hedef URL'i yükler
        }
    }

    class Coordinator: NSObject, WKNavigationDelegate { // WKWebView olaylarını yakalayan sınıf
        var parent: WebViewBox // Üst yapı referansı
        var lastTrigger: UUID? // Son tetiklenen UUID

        init(_ parent: WebViewBox) { // Başlatıcı
            self.parent = parent // Referansı atar
        }

        func webView(_ webView: WKWebView, didStartProvisionalNavigation navigation: WKNavigation!) { // Yükleme başladığında
            DispatchQueue.main.async { // Ana iş parçacığı
                self.parent.isLoading = true // Yükleniyor aktif
                self.parent.errorMessage = nil // Hata yok
            }
        }

        func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) { // Sayfa başarıyla yüklendiğinde
            DispatchQueue.main.async { // Ana iş parçacığı
                self.parent.isLoading = false // Yükleniyor bitti
            }
        }

        func webView(_ webView: WKWebView, didFail navigation: WKNavigation!, withError error: Error) { // Yükleme sırasında hata olursa
            DispatchQueue.main.async { // Ana iş parçacığı
                self.parent.isLoading = false // Yükleniyor bitti
                self.parent.errorMessage = error.localizedDescription // Hata mesajını gösterir
            }
        }

        func webView(_ webView: WKWebView, didFailProvisionalNavigation navigation: WKNavigation!, withError error: Error) { // Sunucuya bağlanırken/ilk yüklemede hata olursa
            DispatchQueue.main.async { // Ana iş parçacığı
                self.parent.isLoading = false // Yükleniyor bitti
                self.parent.errorMessage = error.localizedDescription // Hata mesajını gösterir
            }
        }
    }
}
