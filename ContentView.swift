import SwiftUI // SwiftUI arayüz bileşenleri için
import WebKit  // WKWebView tarayıcı bileşeni için

struct ContentView: View { // Ana ekran görünümü
    private let targetURL = URL(string: "https://haxbey.com")! // Açılacak site adresi (kendi adresinle değiştir)

    var body: some View { // Ekran yerleşimi
        ZStack { // Katmanları üst üste koyar
            Color(red: 0.04, green: 0.04, blue: 0.05) // Tüm ekranın koyu arka plan rengi
                .ignoresSafeArea() // Arka planı üst ve alt dahil tüm ekrana yayar

            WebViewBox(url: targetURL) // WebView bileşeni
                .ignoresSafeArea() // Dış çerçeveyi kenarlara kadar uzatır
        }
        .background(Color(red: 0.04, green: 0.04, blue: 0.05)) // Dış arka planı koyu sabitler
        .ignoresSafeArea() // Dış görünümü tam ekran yapar
    }
}

struct WebViewBox: UIViewRepresentable { // WKWebView'i SwiftUI'a bağlayan yapı
    let url: URL // Yüklenecek web adresi

    func makeUIView(context: Context) -> WKWebView { // WebView nesnesini oluşturur
        let config = WKWebViewConfiguration() // WebView yapılandırması
        config.allowsInlineMediaPlayback = true // Medyaların sayfa içinde oynatılmasını sağlar

        let webView = WKWebView(frame: .zero, configuration: config) // WebView örneği oluşturur
        let darkColor = UIColor(red: 0.04, green: 0.04, blue: 0.05, alpha: 1.0) // Koyu tema rengi

        webView.backgroundColor = darkColor // WebView arka planını koyu yapar
        webView.isOpaque = false // Beyaz arka plan görünmesini engeller
        webView.scrollView.backgroundColor = darkColor // Kaydırma alanının arkasını koyu yapar
        webView.scrollView.contentInsetAdjustmentBehavior = .never // Otomatik sistem boşluklarını kapatır

        // Üstteki saat/şarj alanının altına girmemesi için sayfa içeriğini üstten 54 pt aşağı başlatır
        let topInset: CGFloat = 54 // Gerekirse 48 - 60 arası ayarlayabilirsin
        webView.scrollView.contentInset = UIEdgeInsets(top: topInset, left: 0, bottom: 0, right: 0) // İçerik başlangıç boşluğu
        webView.scrollView.scrollIndicatorInsets = UIEdgeInsets(top: topInset, left: 0, bottom: 0, right: 0) // Kaydırma çubuğu üst payı

        return webView // Hazırlanan WebView'i döndürür
    }

    func updateUIView(_ uiView: WKWebView, context: Context) { // Görünüm güncellendiğinde çalışır
        if uiView.url != url { // Adres değiştiyse veya ilk açılışsa
            uiView.load(URLRequest(url: url)) // Hedef sayfayı yükler
        }
    }
}
