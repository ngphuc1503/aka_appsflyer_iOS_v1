import UIKit
import AppsFlyerLib
import AppTrackingTransparency
import AdSupport
import SwiftUI

//@UIApplicationMain
class AppDelegate: UIResponder, UIApplicationDelegate {
    var appState: AppState?
    private var lastDeepLinkValue: String? = nil

    func application(
        _ application: UIApplication,
        didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
    ) -> Bool {
        
        AppsFlyerLib.shared().appsFlyerDevKey = "cYmtVpJCBSET23rRv4GWXa"
        AppsFlyerLib.shared().appleAppID = "6754365008"
        AppsFlyerLib.shared().customerUserID = "phuc.le@akadigital.vn"
        AppsFlyerLib.shared().isDebug = true
        AppsFlyerLib.shared().delegate = self
        AppsFlyerLib.shared().deepLinkDelegate = self
        AppsFlyerLib.shared().appInviteOneLinkID = "lO9e"
        AppsFlyerLib.shared().oneLinkCustomDomains = ["staging.akadigital.net"]
        print("🎯 [AppDelegate] AppState reference:", self.appState as Any)
        
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(didBecomeActiveNotification),
            name: UIApplication.didBecomeActiveNotification,
            object: nil
        )

        application.registerForRemoteNotifications()

        return true
    }

    func application(_ application: UIApplication,
                     didRegisterForRemoteNotificationsWithDeviceToken deviceToken: Data) {
        AppsFlyerLib.shared().useUninstallSandbox = true
        AppsFlyerLib.shared().registerUninstall(deviceToken)
        print("📨 [AFSDK] Registered uninstall token (sandbox mode)")
    }

    // ✅ CHANGED — hiển thị ATT prompt sau khi app active
    @objc func didBecomeActiveNotification() {
        if #available(iOS 14, *) {
            ATTrackingManager.requestTrackingAuthorization { status in
                switch status {
                case .authorized:
                    print("✅ [ATT] User allowed tracking")
                case .denied:
                    print("🛑 [ATT] User denied tracking")
                case .restricted:
                    print("🚫 [ATT] Tracking is restricted")
                case .notDetermined:
                    print("⏳ [ATT] User hasn't determined yet")
                @unknown default:
                    print("⚠️ [ATT] Unknown status")
                }

                DispatchQueue.main.async {
                    AppsFlyerLib.shared().start { (result, error) in
                        if let error = error {
                            print("❌ [AFSDK] Start failed: \(error.localizedDescription)")
                        } else {
                            print("✅ [AFSDK] AppsFlyer SDK started successfully: \(String(describing: result))")
                        }
                    }
                }
            }
        } else {
            // ✅ CHANGED — fallback cho iOS < 14
            AppsFlyerLib.shared().start { (result, error) in
                if let error = error {
                    print("❌ [AFSDK] Start failed: \(error.localizedDescription)")
                } else {
                    print("✅ [AFSDK] AppsFlyer SDK started successfully: \(String(describing: result))")
                }
            }
        }
    }
    
    // ✅ Universal Links
    func application(_ application: UIApplication,
                     continue userActivity: NSUserActivity,
                     restorationHandler: @escaping ([UIUserActivityRestoring]?) -> Void) -> Bool {
        AppsFlyerLib.shared().continue(userActivity, restorationHandler: nil)
        print("🎯 [AFSDK] continue()")

        if let url = userActivity.webpageURL {
            print("🌐 [AFSDK] Universal Link received: \(url.absoluteString)")
            print("📄 [AFSDK] Path: \(url.path)")
            if let query = url.query {
                print("🔍 [AFSDK] Query parameters: \(query)")
            }
        } else {
            print("⚠️ [AFSDK] No webpageURL found in userActivity")
        }
        return true
    }
    
//    func application(_ app: UIApplication,
//                     open url: URL,
//                     options: [UIApplication.OpenURLOptionsKey : Any] = [:]) -> Bool {
//        print("🚀 [AFSDK] [AppDelegate] Open URL received: \(url)")
//        AppsFlyerLib.shared().handleOpen(url, options: options)
//        print("🎯 [AFSDK] handleOpen(): \(url)")
//
//        if url.scheme == "akadigital" {
//            let host = url.host?.lowercased() ?? ""
//            DispatchQueue.main.async {
//                guard let appState = self.appState else {
//                    print("⚠️ [AppDelegate] appState is nil — can't navigate.")
//                    return
//                }
//                
//                switch host {
//                case "deeplinkview":
//                    self.appState?.currentScreen = "DeeplinkView"
//                    print("✅ Redirected to DeeplinkView via AppDelegate")
//                case "signupview":
//                    self.appState?.currentScreen = "SignUpView"
//                    print("✅ Redirected to SignUpView via AppDelegate")
//                case "inviteview":
//                    self.appState?.currentScreen = "InviteView"
//                    print("✅ Redirected to InviteView via AppDelegate")
//                case "bankingview":
//                    self.appState?.currentScreen = "BankingView"
//                    print("✅ Redirected to BankingView via AppDelegate")
//                default:
//                    self.appState?.currentScreen = "LogInView"
//                }
//            }
//        }
//        return true
//    }
    
    func application(_ app: UIApplication,
                     open url: URL,
                     options: [UIApplication.OpenURLOptionsKey : Any] = [:]) -> Bool {

        print("🚀 [AFSDK] [AppDelegate] Open URL received: \(url)")
        AppsFlyerLib.shared().handleOpen(url, options: options)
        print("🎯 [AFSDK] handleOpen(): \(url)")

        guard url.scheme == "akadigital" else {
            return true
        }

        let host = url.host?.lowercased() ?? ""

        DispatchQueue.main.async {
            guard let appState = self.appState else {
                print("⚠️ [AppDelegate] appState is nil — can't navigate.")
                return
            }

            switch host {

            case "signupview":
                appState.presentedScreen = .signup
                print("✅ Redirected to SignUpView via AppDelegate")

            case "inviteview":
                appState.presentedScreen = .invite
                print("✅ Redirected to InviteView via AppDelegate")

            case "bankingview":
                appState.presentedScreen = .banking
                print("✅ Redirected to BankingView via AppDelegate")

            default:
                print("ℹ️ Unknown deeplink host: \(host) — stay on LoginView")
                appState.presentedScreen = nil
            }
        }

        return true
    }

    // Report Push Notification attribution data for re-engagements
    func application(_ application: UIApplication,
                     didReceiveRemoteNotification userInfo: [AnyHashable : Any],
                     fetchCompletionHandler completionHandler: @escaping (UIBackgroundFetchResult) -> Void) {
        AppsFlyerLib.shared().handlePushNotification(userInfo)
        print(" [AFSDK] handlePushNotification(): \(userInfo) ")
    }

    fileprivate func walkToSceneWithParams(deepLinkData: [String: Any]?) {
        NotificationCenter.default.post(
            name: Notification.Name("AFDeepLinkReceived"),
            object: nil,
            userInfo: deepLinkData
        )
    }

    private func logTestEvent() {
        AppsFlyerLib.shared().logEvent("af_test_event",
          withValues: [
             AFEventParamPrice: 20,
             AFEventParamContentId: "123456"
        ])
    }
    
    func onAppOpenAttribution(_ attributionData: [AnyHashable : Any]) {
        print("📲 [AFSDK] Deeplink data: \(attributionData)")
    }
    
    func onAppOpenAttributionFailure(_ error: Error!) {
        print("❌ [AFSDK] Deeplink attribution error: \(error.localizedDescription)")
    }
    
    func application(
        _ application: UIApplication,
        configurationForConnecting connectingSceneSession: UISceneSession,
        options: UIScene.ConnectionOptions
    ) -> UISceneConfiguration {
        return UISceneConfiguration(name: "Default Configuration", sessionRole: connectingSceneSession.role)
    }

    func application(
        _ application: UIApplication,
        didDiscardSceneSessions sceneSessions: Set<UISceneSession>
    ) {}
}

extension AppDelegate: DeepLinkDelegate {
     
    func didResolveDeepLink(_ result: DeepLinkResult) {


        print("🔍 [AFSDK] didResolveDeepLink called")
        print("📦 [AFSDK] Result status: \(result.status.rawValue)")

        if let error = result.error {
            print("❌ [AFSDK] DeepLink error: \(error.localizedDescription)")
        }

        guard let deepLinkObj = result.deepLink else {
            print("⚠️ [AFSDK] No DeepLink object found in result")
            return
        }

        if let currentValue = deepLinkObj.deeplinkValue {
            if currentValue == lastDeepLinkValue {
                print("⚠️ [AFSDK] Duplicate deeplink ignored: \(currentValue)")
                return
            }
            lastDeepLinkValue = currentValue
        }
        
        print("🧩 [AFSDK] DeepLink object raw: \(deepLinkObj.toString())")
        print("🔑 [AFSDK] deepLinkValue: \(String(describing: deepLinkObj.deeplinkValue))")
//        print("🔑 [AFSDK] isDeferred: \(deepLinkObj.isDeferred)")

//        print("📜 [AFSDK] --- DeepLink Click Event ---")
//        for (key, value) in deepLinkObj.clickEvent {
//            print("👉 \(key): \(value)")
//        }
        
        sendLogToGoogleSheet(
            method: "didResolveDeepLink",
            data: deepLinkObj.clickEvent
        )

        NotificationCenter.default.post(
            name: Notification.Name("AFDeepLinkReceived"),
            object: nil,
            userInfo: deepLinkObj.clickEvent
        )

        DispatchQueue.main.async {
            if let value = deepLinkObj.deeplinkValue {
                print("🚀 [AFSDK] Navigating to: \(value)")
                self.walkToSceneWithParams(deepLinkData: deepLinkObj.clickEvent)
            } else {
                print("⚠️ [AFSDK] deepLinkValue nil — fallback to default screen")
                self.walkToSceneWithParams(deepLinkData: deepLinkObj.clickEvent)
            }
        }
    }
}

extension AppDelegate: AppsFlyerLibDelegate {
     
    func onConversionDataSuccess(_ data: [AnyHashable: Any]) {
        
        print("🎯 [AFSDK] Conversion data: \(data)")
        
        sendLogToGoogleSheet(
            method: "onConversionDataSuccess",
            data: data
        )

        if let status = data["af_status"] as? String {
            if (status == "Non-organic") {
                if let sourceID = data["media_source"],
                    let campaign = data["campaign"] {
                    print("[AFSDK] This is a Non-Organic install. Media source: \(sourceID)  Campaign: \(campaign)")
                }
            } else {
                print("[AFSDK] This is an organic install.")
            }
            if let is_first_launch = data["is_first_launch"] as? Bool,
                is_first_launch {
                print("[AFSDK] First Launch")
            } else {
                print("[AFSDK] Not First Launch")
            }
        }
    }
    
    func onConversionDataFail(_ error: Error) {
        print("❌ [AFSDK] Conversion data error: \(error.localizedDescription)")
        
        sendLogToGoogleSheet(
            method: "onConversionDataFail",
            data: error
        )
    }
}
