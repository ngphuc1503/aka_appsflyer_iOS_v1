import SwiftUI

struct LogInView: View {
    @State private var email: String = ""
    @State private var password: String = ""
    @State private var isShowingSignUp: Bool = false
    @State private var showHome: Bool = false
    @State private var loginError: String = ""
    @State private var showAlert: Bool = false
    @State private var alertMessage: String = ""
    let demoEmail = "beta_tester@example.com"
    let demoPassword = "Test1234!"
    // Kiểm tra môi trường TestFlight / beta
    var isBetaEnvironment: Bool {
        #if targetEnvironment(simulator)
        return true
        #else
        if let appStoreReceiptURL = Bundle.main.appStoreReceiptURL?.lastPathComponent {
            return appStoreReceiptURL == "sandboxReceipt"
        }
        return false
        #endif
    }
    
    var body: some View {
        NavigationStack {
            ZStack {
                // Background gradient
                LinearGradient(colors: [Color.purple.opacity(0.6), Color.blue.opacity(0.6)],
                               startPoint: .topLeading,
                               endPoint: .bottomTrailing)
                .ignoresSafeArea()
                
                VStack(spacing: 30) {
                    Text("Welcome Back")
                        .font(.system(size: 40, weight: .bold, design: .rounded))
                        .foregroundColor(.white)
                    
                    Text("Log in to your account")
                        .font(.title2)
                        .foregroundColor(.white.opacity(0.9))
                    
                    VStack(spacing: 20) {
                        // Email Field with icon
                        HStack {
                            Image(systemName: "envelope.fill")
                                .foregroundColor(.gray)
                            TextField("Email", text: $email)
                                .autocapitalization(.none)
                                .keyboardType(.emailAddress)
                                .foregroundColor(.black)
                        }
                        .padding()
                        .background(Color.white.opacity(0.9))
                        .cornerRadius(12)
                        .shadow(radius: 2)
                        
                        // Password Field with icon
                        HStack {
                            Image(systemName: "lock.fill")
                                .foregroundColor(.gray)
                            SecureField("Password", text: $password)
                                .foregroundColor(.black)
                        }
                        .padding()
                        .background(Color.white.opacity(0.9))
                        .cornerRadius(12)
                        .shadow(radius: 2)
                    }
                    .padding(.horizontal, 30)
                    
                    // Hiển thị lỗi login nếu có
                    if !loginError.isEmpty {
                        Text(loginError)
                            .foregroundColor(.red)
                            .padding(.top, 5)
                    }
                    
                    Button(action: {
                        login(email: email, password: password)
                    }) {
                        Text("Log In")
                            .font(.headline)
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(
                                LinearGradient(colors: [Color.blue, Color.purple],
                                               startPoint: .leading,
                                               endPoint: .trailing)
                            )
                            .cornerRadius(12)
                            .shadow(radius: 5)
                    }
                    .padding(.horizontal, 30)
                    
                    // Navigate to Sign Up
                    HStack {
                        Text("Don't have an account?")
                            .foregroundColor(.white.opacity(0.9))
                        NavigationLink(destination: SignUpView()) {
                            Text("Sign Up")
                                .foregroundColor(.white)
                                .fontWeight(.bold)
                        }
                    }
                    
                    Spacer()
                }
                .padding(.top, 50)
                .onAppear {
                    if let savedEmail = UserDefaults.standard.string(forKey: "savedEmail"),
                       let savedPassword = UserDefaults.standard.string(forKey: "savedPassword") {
                        email = savedEmail
                        password = savedPassword
                        print("📩 Autofilled from signup: \(savedEmail)")
                    } else {
                        email = demoEmail
                        password = demoPassword
                        print("🧪 Autofilled demo account")
                    }
                }
            }
            .fullScreenCover(isPresented: $showHome) {
                NavigationStack {
//                    HomeView(username: email)
                    BankingView(username: email)

                }
            }
            // 👉 Gắn Alert ở đây
            .alert(isPresented: $showAlert) {
                Alert(title: Text(alertMessage.contains("Successful") ? "✅ Login Successful" : "❌ Login Failed"),
                      message: Text(alertMessage),
                      dismissButton: .default(Text("OK")) {
                          if alertMessage.contains("Successful") {
                              // Sau khi user nhấn OK, mới mở HomeView
                              showHome = true
                          }
                      })
            }
        }
    }
    
    // MARK: - Hàm login
    func login(email: String, password: String) {
        let savedEmail = UserDefaults.standard.string(forKey: "savedEmail")
        let savedPassword = UserDefaults.standard.string(forKey: "savedPassword")
        
        // Nếu có tài khoản signup -> kiểm tra trước
        if let savedEmail = savedEmail,
           let savedPassword = savedPassword,
           email == savedEmail && password == savedPassword {
            loginSuccess()
            return
        }
        
        // Nếu không có hoặc không khớp -> fallback về demo account
        if email == demoEmail && password == demoPassword {
            loginSuccess()
        } else {
            loginFail()
        }
    }
    
    private func loginSuccess() {
//        print("✅ Login successful")
        loginError = ""
        alertMessage = "Login Successful - Navigating to home screen"
        showAlert = true
    }
    
    private func loginFail() {
//        print("❌ Login failed")
        loginError = "Invalid email or password"
        alertMessage = "Login Failed - Invalid email or password"
        showAlert = true
    }
}

#Preview {
    LogInView()
}
