import SwiftUI

struct SplashView: View {
    var body: some View {
        GeometryReader { geometry in
            ZStack {
                // Arka plan rengi - tema rengine göre ayarlanabilir
                Color.black.ignoresSafeArea()
                
                VStack(spacing: 0) {
                    Spacer()
                    
                    // Logo
                    Image("NotasyoNSplash")
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                        .frame(maxWidth: min(geometry.size.width * 0.6, 300),
                               maxHeight: min(geometry.size.height * 0.4, 300))
                        .padding(.horizontal, 32)
                    
                    Spacer()
                }
            }
        }
    }
}

#Preview {
    SplashView()
}

