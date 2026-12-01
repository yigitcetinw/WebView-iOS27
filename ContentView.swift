import SwiftUI // SwiftUI arayüz bileşenleri için
import WebKit  // WKWebView tarayıcı bileşeni için

struct ContentView: View { // Ana ekran görünümü
    private let targetURL = URL(string: "https://haxbeysoftware.alwaysdata.net/")! // Açılacak site adresi (kendi URL'inle değiştir)

    var body: some View { // Ekran yerleşimi
        ZStack { // Katmanları üst üste koyar
            Color(red: 0.04, green: 0.04, blue: 0.05) // Koyu arka plan rengi
                .ignoresSafeArea() // Arka planı üst ve alt güvenli alan dahil tüm ekrana yayar

            WebViewBox(url: targetURL) // WebView bileşeni
                .ignoresSafeArea() // Üstteki ve alttaki güvenli alan boşluklarını kaldırır
        }
        .background(Color(red: 0.04, green: 0.04, blue: 0.05)) // Dış arka planı koyu yapar
        .ignoresSafeArea() // Dış görünümü de tam ekran yapar
    }
}

struct WebViewBox: UIViewRepresentable { // WKWebView'i SwiftUI'a bağlayan yapı
    let url: URL // Yüklenecek adres

    func makeUIView(context: Context) -> WKWebView { // WebView'i oluşturur
        let config = WKWebViewConfiguration() // WebView ayar nesnesi
        config.allowsInlineMediaPlayback = true // Medyaların sayfa içinde oynatılmasını sağlar

        let webView = WKWebView(frame: .zero, configuration: config) // WebView örneği oluşturur
        webView.backgroundColor = UIColor(red: 0.04, green: 0.04, blue: 0.05, alpha: 1.0) // WebView arka planını koyu yapar
        webView.isOpaque = false // Beyaz katman görünmesini engeller
        webView.scrollView.backgroundColor = UIColor(red: 0.04, green: 0.04, blue: 0.05, alpha: 1.0) // Kaydırma alanının arkasını koyu yapar
        webView.scrollView.contentInsetAdjustmentBehavior = .never // iOS'un otomatik üst/alt boşluk eklemesini kapatır

        return webView // Hazırlanan WebView'i döndürür
    }

    func updateUIView(_ uiView: WKWebView, context: Context) { // Görünüm güncellendiğinde çalışır
        if uiView.url != url { // Adres değiştiyse veya henüz yüklenmediyse
            uiView.load(URLRequest(url: url)) // Sayfayı yükler
        }
    }
}
