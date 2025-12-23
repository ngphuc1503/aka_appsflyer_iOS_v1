import SwiftUI
import AppsFlyerLib

struct HomeView: View {
    var username: String
    @Environment(\.dismiss) var dismiss
    
    @State private var inviteLink: String? = nil
    @State private var isCopied = false
    @State private var isGenerating = false
    
    // Alert state
    @State private var showAlert = false
    @State private var alertMessage = ""
    
    var body: some View {
        VStack(spacing: 20) {
            // --- Top Texts ---
            VStack(spacing: 8) {
                Text("Hello, \(username)!")
                    .font(.headline)
                    .fontWeight(.bold)
                    .foregroundColor(.black)
                
                Text("Welcome to Aka Digital")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                    .foregroundColor(.black)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal)
            }
            .padding(.top, 50)
            
            Spacer()
            
            // --- Event Buttons Section ---
            VStack(spacing: 16) {
                HStack(spacing: 16) {
                    Button("Add to Cart") {
                        logAddToCart()
                    }
                    .buttonStyle(BlackButtonStyle())
                    
                    Button("Initiated Checkout") {
                        logInitiatedCheckout()
                    }
                    .buttonStyle(BlackButtonStyle())
                }
                
                HStack(spacing: 16) {
                    Button("Purchase") {
                        logPurchase()
                    }
                    .buttonStyle(BlackButtonStyle())
                    
                    Button("Invite") {
                        logInvite()
                    }
                    .buttonStyle(BlackButtonStyle())
                }
                
                HStack(spacing: 16) {
                    Button("Content View") {
                        logContentView()
                    }
                    .buttonStyle(BlackButtonStyle())
                    
                    Button("Add Payment Info") {
                        logAddPaymentInfo()
                    }
                    .buttonStyle(BlackButtonStyle())
                }

                HStack(spacing: 16) {
                    Button("Add to Wishlist") {
                        logAddToWishlist()
                    }
                    .buttonStyle(BlackButtonStyle())

                    Button("Level Achieved") {
                        logLevelAchieved()
                    }
                    .buttonStyle(BlackButtonStyle())
                }
            }
            .padding(.horizontal, 30)
            
            Spacer()
            
            // --- Invite Link Section ---
            VStack(spacing: 8) {
                if let link = inviteLink {
                    HStack {
                        Text(link)
                            .font(.footnote)
                            .foregroundColor(.blue)
                            .lineLimit(1)
                            .truncationMode(.middle)
                            .frame(maxWidth: .infinity, alignment: .leading)
                        
                        Button(action: {
                            UIPasteboard.general.string = link
                            withAnimation { isCopied = true }
                            DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                                withAnimation { isCopied = false }
                            }
                        }) {
                            Image(systemName: isCopied ? "checkmark.circle.fill" : "doc.on.doc")
                                .foregroundColor(isCopied ? .green : .gray)
                        }
                    }
                    .padding(.horizontal, 30)
                } else {
                    Rectangle()
                        .fill(Color.clear)
                        .frame(height: 20)
                        .padding(.horizontal, 30)
                }
                
                Button(action: generateInviteLink) {
                    if isGenerating {
                        ProgressView()
                            .tint(.white)
                            .frame(maxWidth: .infinity, minHeight: 50)
                            .background(Color.black)
                            .cornerRadius(10)
                    } else {
                        Text("Generate Invite Link")
                            .fontWeight(.bold)
                            .frame(maxWidth: .infinity, minHeight: 50)
                            .background(Color.black)
                            .foregroundColor(.white)
                            .cornerRadius(10)
                    }
                }
                .padding(.horizontal, 30)
            }
            
            Button(action: { dismiss() }) {
                Text("Log Out")
                    .fontWeight(.bold)
                    .frame(maxWidth: .infinity, minHeight: 50)
                    .background(Color.black)
                    .foregroundColor(.white)
                    .cornerRadius(10)
            }
            .padding(.horizontal, 30)
            .padding(.bottom, 50)
        }
        .background(
            LinearGradient(
                gradient: Gradient(colors: [Color.yellow, Color.white]),
                startPoint: .top,
                endPoint: .bottom
            ).ignoresSafeArea()
        )
        .alert(isPresented: $showAlert) {
            Alert(title: Text("Event Logging"), message: Text(alertMessage), dismissButton: .default(Text("OK")))
        }
    }
    
    // MARK: - AppsFlyer Event Logging with Alert
    private func logAddToCart() {
        AppsFlyerLib.shared().logEvent(AFEventAddToCart,
                                       withValues: [
                                        AFEventParamContent: "Sample Item",
                                        AFEventParamContentId: "SKU12345",
                                        AFEventParamPrice: 100,
                                        AFEventParamCurrency: "USD"
                                       ])
        showResultAlert(success: true, event: "Add to Cart")
        
        let params: [String: Any] = [
            "af_content": "Sample Item",
            "af_content_id": "SKU12345",
            "af_price": 100,
            "af_currency": "USD",
            "username": username
        ]
        sendLogToGoogleSheet(method: "logAddToCart", data: params)
    }
    
    private func logInitiatedCheckout() {
        AppsFlyerLib.shared().logEvent(AFEventInitiatedCheckout,
                                       withValues: [
                                        AFEventParamContent: "Sample Item",
                                        AFEventParamContentId: "SKU12345",
                                        AFEventParamPrice: 100,
                                        AFEventParamCurrency: "USD"
                                       ])
        showResultAlert(success: true, event: "Initiated Checkout")
        
        let params: [String: Any] = [
            "af_content": "Sample Item",
            "af_content_id": "SKU12345",
            "af_price": 100,
            "af_currency": "USD",
            "username": username
        ]
        sendLogToGoogleSheet(method: "logInitiatedCheckout", data: params)
    }
    
    private func logPurchase() {
        AppsFlyerLib.shared().logEvent(AFEventPurchase,
                                       withValues: [
                                        AFEventParamContentId: "1234567",
                                        AFEventParamContentType: "category_a",
                                        AFEventParamRevenue: 200000,
                                        AFEventParamCurrency: "VND"
                                       ])
        showResultAlert(success: true, event: "Purchase")
        
        let params: [String: Any] = [
            "af_content_id": "1234567",
            "af_content_type": "category_a",
            "af_revenue": 200000,
            "af_currency": "VND",
            "username": username
        ]
        sendLogToGoogleSheet(method: "logPurchase", data: params)
    }
    
    private func logInvite() {
        AppsFlyerLib.shared().logEvent(AFEventInvite,
                                       withValues: [
                                        AFEventParamContent: "Invite Link",
                                        AFEventParamContentId: username
                                       ])
        showResultAlert(success: true, event: "Invite")
        
        let params: [String: Any] = [
            "af_content": "Invite Link",
            "af_content_id": username,
            "username": username
        ]
        sendLogToGoogleSheet(method: "logInvite", data: params)
    }
    
    private func logContentView() {
        AppsFlyerLib.shared().logEvent(AFEventContentView,
                                       withValues: [
                                        AFEventParamContentId: "SKU12345",
                                        AFEventParamContentType: "product_page",
                                        AFEventParamPrice: 100,
                                        AFEventParamCurrency: "USD"
                                       ])
        showResultAlert(success: true, event: "Content View")
        
        let params: [String: Any] = [
            "af_content_id": "SKU12345",
            "af_content_type": "product_page",
            "af_price": 100,
            "af_currency": "USD",
            "username": username
        ]
        sendLogToGoogleSheet(method: "logContentView", data: params)
    }
    
    private func logAddPaymentInfo() {
        AppsFlyerLib.shared().logEvent(AFEventAddPaymentInfo,
                                       withValues: [
                                        AFEventParamSuccess: true,
                                        AFEventParamContentType: "credit_card"
                                       ])
        showResultAlert(success: true, event: "Add Payment Info")
        
        let params: [String: Any] = [
            "af_success": true,
            "af_content_type": "credit_card",
            "username": username
        ]
        sendLogToGoogleSheet(method: "logAddPaymentInfo", data: params)
    }
    private func logAddToWishlist() {
        AppsFlyerLib.shared().logEvent(AFEventAddToWishlist,
                                       withValues: [
                                        AFEventParamPrice: 100,
                                        AFEventParamContentId: "SKU12345",
                                        AFEventParamContentType: "product_page",
                                        AFEventParamContent: "Sample Item",
                                        AFEventParamQuantity: 2,
                                        AFEventParamCurrency: "USD"
                                       ])
        
        showResultAlert(success: true, event: "Add To Wishlist")
        
        let params: [String: Any] = [
            "af_price": 100,
            "af_content_id": "SKU12345",
            "af_content_type": "product_page",
            "af_content": "Sample Item",
            "af_currency": "USD",
            "af_quantity":2,
            "username": username
        ]
        sendLogToGoogleSheet(method: "logAddToWishlist", data: params)
    }

    private func logLevelAchieved() {
        AppsFlyerLib.shared().logEvent(AFEventLevelAchieved,
                                       withValues: [
                                        AFEventParamLevel:5,
                                        AFEventParamScore:1200
                                       ])
        
        showResultAlert(success: true, event: "Level Achieved")
        
        let params: [String: Any] = [
            "af_level": 5,
            "af_score": 1200,
            "username": username
        ]
        sendLogToGoogleSheet(method: "logLevelAchieved", data: params)
    }

    
    private func showResultAlert(success: Bool, event: String) {
        alertMessage = success ? "\(event) logged successfully" : "\(event) logging failed"
        showAlert = true
    }
    
    // MARK: - Generate Invite Link
    private func generateInviteLink() {
        isGenerating = true
        inviteLink = nil
        
        AppsFlyerShareInviteHelper.generateInviteUrl(
            linkGenerator: { generator in
                var params: [String: String] = [:]
                
                func addParam(_ key: String, _ value: String) {
                    generator.addParameterValue(value, forKey: key)
                    params[key] = value
                }
                
                addParam("deep_link_value", "InviteView")
                addParam("deep_link_sub1", "invite_link")
                addParam("deep_link_sub2", username)
                addParam("af_sub1", username)
                addParam("af_sub2", "af_sub2")
                addParam("af_force_deeplink", "true")
                addParam("pid", "af_app_invites")
                addParam("media_source", "af_app_invites")
                addParam("is_retargeting", "true")
                addParam("af_reengagement_window", "30d")
                generator.setCampaign("user_invite")
                generator.setChannel("mobile_share")
                generator.brandDomain = "staging.akadigital.net"
                generator.setReferrerCustomerId(username)
                
                sendLogToGoogleSheet(method: "generateInviteUrl", data: params)
                return generator
            },
            completionHandler: { url in
                DispatchQueue.main.async {
                    isGenerating = false
                    if let url = url {
                        self.inviteLink = url.absoluteString
                        NSLog("[AFSDK] Generated invite link: \(url.absoluteString)")
                    } else {
                        self.inviteLink = "Error: Could not generate link"
                        print("[AFSDK] Invite link is nil")
                    }
                }
            }
        )
    }
}

// MARK: - Black Button Style
struct BlackButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .frame(maxWidth: .infinity, minHeight: 50)
            .background(Color.black)
            .foregroundColor(.white)
            .cornerRadius(10)
            .opacity(configuration.isPressed ? 0.7 : 1)
    }
}

struct HomeView_Previews: PreviewProvider {
    static var previews: some View {
        NavigationStack {
            HomeView(username: "SomeUser")
        }
    }
}
