import SwiftUI
import UIKit
import AppsFlyerLib

@main
struct aka_appsflyer_iOS_v1App: App {
    @StateObject var appState = AppState()
    @UIApplicationDelegateAdaptor(AppDelegate.self) var appDelegate

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(appState)
                .onAppear {
                    appDelegate.appState = appState
                    print("🧩 [onAppear] AppState re-assigned:", appState)
                }
                .onReceive(NotificationCenter.default.publisher(for: Notification.Name("AFDeepLinkReceived"))) { notification in
                    if let userInfo = notification.userInfo,
                       let deepLinkValue = userInfo["deep_link_value"] as? String {
                        print("🔗 [AFSDK] [SwiftUI] Received deep_link_value: \(deepLinkValue)")
                        handleDeepLink(value: deepLinkValue, data: userInfo)
                    }
                }

                .onOpenURL { url in
                    print("🌐 [AFSDK] [SwiftUI] onOpenURL received: \(url)")
                    AppsFlyerLib.shared().handleOpen(url, options: [:])
                    
                    sendLogToGoogleSheet(
                        method: "onOpenURL",
                        data: ["url": url.absoluteString]
                    )
                    
                    handleURL(url)
                }
        }
    }
    
    private func handleDeepLink(value: String, data: [AnyHashable: Any]) {
        DispatchQueue.main.async {
            // ✅ Lưu deep link data vào AppState
            if let dict = data as? [String: Any] {
                appState.deepLinkData = dict

                sendLogToGoogleSheet(
                    method: "handleDeepLink",
                    data: dict
                )
            }
            
            switch value {
            case "DeeplinkView":
                appState.presentedScreen = .deeplink
            case "SignUpView":
                appState.presentedScreen = .signup
            case "InviteView":
                appState.presentedScreen = .invite
            case "BankingView":
                appState.presentedScreen = .banking
            default:
                appState.presentedScreen = nil
            }
            print("🚀 [AFSDK] [SwiftUI] Navigated via deep_link_value → \(value)")
        }
    }
    
    private func handleURL(_ url: URL) {
        guard url.scheme == "akadigital" else { return }
        let host = url.host?.lowercased() ?? ""

        if let components = URLComponents(url: url, resolvingAgainstBaseURL: false),
           let queryItems = components.queryItems {

            if let afDpValue = queryItems.first(where: { $0.name == "af_dp" })?.value,
               let afDpURL = URL(string: afDpValue),
               let dpComponents = URLComponents(url: afDpURL, resolvingAgainstBaseURL: false),
               let dpQueryItems = dpComponents.queryItems {

                let fallbackParams = dpQueryItems.reduce(into: [String: String]()) {
                    $0[$1.name] = $1.value ?? ""
                }
                print("🧩 [AFSDK] [Fallback] Fallback af_dp params: \(fallbackParams)")
                
                sendLogToGoogleSheet(
                    method: "handleURL_fallback",
                    data: fallbackParams
                )
                
            } else {
                print("⚠️ [AFSDK] [Fallback] Fallback af_dp params: null")
            }
        }
        
        DispatchQueue.main.async {
            switch host {
            case "deeplinkview":
                appState.presentedScreen = .deeplink
            case "signupview":
                appState.presentedScreen = .signup
            case "inviteview":
                appState.presentedScreen = .invite
            case "homeview":
                appState.presentedScreen = .home
            case "bankingview":
                appState.presentedScreen = .banking
            default:
                appState.presentedScreen = nil
            }
            print("✅ [AFSDK] [Fallback] Redirected via onOpenURL → \(host)")
        }
    }
}

