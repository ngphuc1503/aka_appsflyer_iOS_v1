//import SwiftUI
//
//struct RootView: View {
//    @EnvironmentObject var appState: AppState
//
//    var body: some View {
//        switch appState.currentScreen {
//        case "DeeplinkView":
//            DeeplinkView(deepLinkData: appState.deepLinkData)
//        case "SignUpView":
//            SignUpView()
//        case "InviteView":
//            InviteView(deepLinkData: appState.deepLinkData)
//        case "BankingView":
//            BankingView(username: "Guest")
//        default:
//            LogInView()
//        }
//    }
//}

import SwiftUI

struct RootView: View {
    @EnvironmentObject var appState: AppState

    var body: some View {
        LogInView()
            .fullScreenCover(item: $appState.presentedScreen) { screen in
                presentedView(for: screen)
            }
    }

    @ViewBuilder
    private func presentedView(for screen: AppScreen) -> some View {
        switch screen {
        case .banking:
            BankingView(username: appState.username)
                .environmentObject(appState)

        case .invite:
            InviteView(deepLinkData: appState.deepLinkData)
                .environmentObject(appState)

        case .deeplink:
            DeeplinkView(deepLinkData: appState.deepLinkData)
                .environmentObject(appState)
            
        case .signup:
            SignUpView()
                .environmentObject(appState)
            
        case .home:
            HomeView(username: appState.username)
                .environmentObject(appState)
        }
    }
}
