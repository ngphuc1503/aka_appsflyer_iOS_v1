import Foundation

class AppState: ObservableObject {
//    @Published var currentScreen: String = "LogInView"
    @Published var presentedScreen: AppScreen? = nil
    @Published var deepLinkData: [String: Any] = [:]
    @Published var username: String = ""
}
