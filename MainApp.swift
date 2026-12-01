import SwiftUI // SwiftUI kütüphanesini içe aktarır

@main // Uygulamanın giriş noktasıdır
struct WebViewiOS27App: App { // Ana uygulama yapısı
    var body: some Scene { // Sahne tanımı
        WindowGroup { // Ana pencere grubu
            ContentView() // İlk açılacak görünüm
                .preferredColorScheme(.dark) // Koyu tema zorlar (üst/alt beyaz boşluk parlamasını azaltır)
        }
    }
}
