import SwiftUI

struct SignUpView: View {
    @Environment(\.dismiss) var dismiss
    
    @State private var email: String = ""
    @State private var password: String = ""
    @State private var showAlert: Bool = false
    @State private var alertTitle: String = ""
    @State private var alertMessage: String = ""
    @State private var isSignUpSuccessful: Bool = false

    var body: some View {
        ZStack {
            // MARK: - Background
            LinearGradient(
                colors: [Color.blue.opacity(0.6), Color.purple.opacity(0.6)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            VStack(spacing: 0) {

                // MARK: - Top Bar (Back)
                HStack {
                    Button {
                        dismiss()
                    } label: {
                        HStack(spacing: 4) {
                            Image(systemName: "chevron.left")
                            Text("Back")
                        }
                    }
                    .foregroundColor(.white)

                    Spacer()
                }
                .padding()

                // MARK: - Content
                VStack(spacing: 30) {
                    Text("Welcome")
                        .font(.system(size: 40, weight: .bold, design: .rounded))
                        .foregroundColor(.white)
                    
                    Text("Create your account")
                        .font(.title2)
                        .foregroundColor(.white.opacity(0.9))
                    
                    VStack(spacing: 20) {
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
                    
                    Button(action: {
                        signUp(email: email, password: password)
                    }) {
                        Text("Sign Up")
                            .font(.headline)
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(
                                LinearGradient(
                                    colors: [Color.purple, Color.blue],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                            .cornerRadius(12)
                            .shadow(radius: 5)
                    }
                    .padding(.horizontal, 30)

                    Spacer()
                }
                .padding(.top, 30)
            }
            .navigationBarHidden(true)
            .navigationBarBackButtonHidden(true)
        }
        .alert(isPresented: $showAlert) {
            Alert(
                title: Text(alertTitle),
                message: Text(alertMessage),
                dismissButton: .default(Text("OK")) {
                    if isSignUpSuccessful {
                        dismiss()
                    }
                }
            )
        }
    }

    // MARK: - Sign Up Logic
    func signUp(email: String, password: String) {
        guard !email.isEmpty, !password.isEmpty else {
            alertTitle = "❌ Sign Up Failed"
            alertMessage = "Email or password cannot be empty."
            isSignUpSuccessful = false
            showAlert = true
            return
        }

        UserDefaults.standard.set(email, forKey: "savedEmail")
        UserDefaults.standard.set(password, forKey: "savedPassword")

        alertTitle = "✅ Sign Up Successful"
        alertMessage = "Your account has been created successfully."
        isSignUpSuccessful = true
        showAlert = true
    }
}
