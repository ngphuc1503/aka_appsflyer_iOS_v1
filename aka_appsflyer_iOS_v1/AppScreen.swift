enum AppScreen: Identifiable {
    case banking
    case invite
    case signup
    case home
    case deeplink
    var id: String {
        String(describing: self)
    }
}
