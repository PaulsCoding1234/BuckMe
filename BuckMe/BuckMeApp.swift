import SwiftUI

@main
struct BuckMeApp: App {
    var body: some Scene {
        WindowGroup { RootView() }
    }
}

enum Route: Hashable {
    case checking, savings, transactions, pay, buckYourself, confirmPayment, perks, video
    case message(Message)
}

struct RootView: View {
    @State private var showSplash = true

    var body: some View {
        GeometryReader { geo in
            // Wide screens keep the phone layout, centred.
            let width = min(geo.size.width, 500)
            let _ = (Design.scale = width / 900)
            ZStack {
                Color.creamPage.ignoresSafeArea()
                MainFlow()
                    .frame(width: width)
                    .id(width)
                if showSplash {
                    SplashView().transition(.opacity)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .statusBarHidden(showSplash)
        .preferredColorScheme(.light)
        .task {
            try? await Task.sleep(for: .seconds(2.2))
            withAnimation(.easeInOut(duration: 0.35)) { showSplash = false }
        }
    }
}

struct MainFlow: View {
    @State private var path: [Route] = []

    var body: some View {
        NavigationStack(path: $path) {
            HomeView(path: $path)
                .toolbar(.hidden, for: .navigationBar)
                .navigationDestination(for: Route.self) { route in
                    destination(route)
                        .toolbar(.hidden, for: .navigationBar)
                        .navigationBarBackButtonHidden()
                }
        }
    }

    @ViewBuilder private func destination(_ route: Route) -> some View {
        switch route {
        case .checking: CheckingView(path: $path)
        case .savings: SavingsView(path: $path)
        case .transactions: TransactionsView()
        case .pay: PaySomeoneView(path: $path)
        case .buckYourself: AmountView(path: $path, mode: .buckYourself)
        case .confirmPayment: AmountView(path: $path, mode: .payLorena)
        case .perks: PerksView()
        case .video: VideoView()
        case .message(let message): MessageView(message: message, path: $path)
        }
    }
}

struct SplashView: View {
    var body: some View {
        GeometryReader { geo in
            ZStack {
                LinearGradient(stops: [.init(color: Color(hex: 0x6C259E), location: 0),
                                       .init(color: Color(hex: 0x7B2DAA), location: 0.40),
                                       .init(color: Color(hex: 0x8D3BB4), location: 0.67),
                                       .init(color: Color(hex: 0x8233B3), location: 0.82),
                                       .init(color: Color(hex: 0x7B2DB0), location: 1)],
                               startPoint: .top, endPoint: .bottom)
                LogoPattern(color: Color(hex: 0xB464C8).opacity(0.22))
                    .mask(LinearGradient(stops: [.init(color: .black, location: 0.6), .init(color: .clear, location: 0.88)],
                                         startPoint: .top, endPoint: .bottom))
                VStack(spacing: u(63)) {
                    LogoMark().fill(Color(hex: 0xF6E9CF)).frame(width: u(398), height: u(434)).offset(x: -u(27))
                    Wordmark(color: Color(hex: 0xF6E9CF), width: u(663))
                }
                .position(x: geo.size.width / 2 - u(2), y: geo.size.height * 0.427)
            }
        }
        .ignoresSafeArea()
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Buck Me")
    }
}
