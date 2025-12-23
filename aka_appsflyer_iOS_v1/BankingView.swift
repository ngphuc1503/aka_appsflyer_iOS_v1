import SwiftUI
import AppsFlyerLib

struct BankingView: View {

    let username: String
    @Environment(\.dismiss) var dismiss

    @State private var inviteLink: String?
    @State private var isGenerating = false
    @State private var isCopied = false

    var body: some View {
        VStack(spacing: 0) {

            // MARK: - Top Bar
            HStack {
                Button {
                    dismiss()
                } label: {
                    HStack(spacing: 4) {
                        Image(systemName: "chevron.left")
                        Text("Back")
                    }
                    .foregroundColor(.blue)
                }

                Spacer()
            }
            .padding()
            .background(Color.white)

            ScrollView {
                VStack(spacing: 24) {

                    // MARK: - Header
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Good morning")
                            .font(.subheadline)
                            .foregroundColor(.black)

                        Text(username)
                            .font(.title)
                            .fontWeight(.bold)
                            .foregroundColor(.black)

                        VStack(alignment: .leading, spacing: 6) {
                            Text("Available Balance")
                                .font(.caption)
                                .foregroundColor(.black)

                            Text("₫ 125,000,000")
                                .font(.title2)
                                .fontWeight(.bold)
                                .foregroundColor(.black)
                        }
                        .padding()
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .overlay(
                            RoundedRectangle(cornerRadius: 12)
                                .stroke(Color.blue, lineWidth: 1)
                        )
                    }
                    .padding(.horizontal)

                    // MARK: - Quick Actions
                    HStack(spacing: 16) {
                        BankingActionButton(title: "Transfer", icon: "arrow.left.arrow.right")
                        BankingActionButton(title: "Pay Bill", icon: "doc.text")
                        BankingActionButton(title: "Savings", icon: "banknote")
                    }
                    .padding(.horizontal)

                    // MARK: - Invite Section
                    VStack(alignment: .leading, spacing: 16) {
                        Text("Invite & Earn")
                            .font(.headline)
                            .foregroundColor(.black)

                        Text("Invite friends to open an account and receive rewards when they successfully register.")
                            .font(.subheadline)
                            .foregroundColor(.black)

                        if let link = inviteLink {
                            HStack {
                                Text(link)
                                    .font(.footnote)
                                    .lineLimit(1)
                                    .truncationMode(.middle)
                                    .foregroundColor(.black)

                                Spacer()

                                Button {
                                    UIPasteboard.general.string = link
                                    withAnimation { isCopied = true }
                                    DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                                        withAnimation { isCopied = false }
                                    }
                                } label: {
                                    Image(systemName: isCopied ? "checkmark.circle.fill" : "doc.on.doc")
                                        .foregroundColor(.blue)
                                }
                            }
                            .padding()
                            .overlay(
                                RoundedRectangle(cornerRadius: 10)
                                    .stroke(Color.blue, lineWidth: 1)
                            )
                        }

                        Button(action: generateInviteLink) {
                            if isGenerating {
                                ProgressView()
                                    .frame(maxWidth: .infinity, minHeight: 48)
                            } else {
                                Text("Invite friends & get rewards")
                                    .fontWeight(.bold)
                                    .frame(maxWidth: .infinity, minHeight: 48)
                            }
                        }
                        .foregroundColor(.blue)
                        .overlay(
                            RoundedRectangle(cornerRadius: 12)
                                .stroke(Color.blue, lineWidth: 1)
                        )
                    }
                    .padding()
                    .overlay(
                        RoundedRectangle(cornerRadius: 16)
                            .stroke(Color.blue, lineWidth: 1)
                    )
                    .padding(.horizontal)
                }
                .padding(.vertical)
            }
        }
        .background(Color.white)
    }

    // MARK: - AppsFlyer Invite Link
    private func generateInviteLink() {
        isGenerating = true
        inviteLink = nil

        AppsFlyerShareInviteHelper.generateInviteUrl(
            linkGenerator: { generator in
                generator.addParameterValue("InviteView", forKey: "deep_link_value")
                generator.addParameterValue(username, forKey: "deep_link_sub2")
                generator.addParameterValue("bank_referral", forKey: "af_sub1")
                generator.addParameterValue("true", forKey: "af_force_deeplink")
                generator.addParameterValue("true", forKey: "is_retargeting")
                generator.addParameterValue("30d", forKey: "af_reengagement_window")

                generator.setCampaign("bank_referral_campaign")
                generator.setChannel("mobile_banking")
                generator.setReferrerCustomerId(username)
                generator.brandDomain = "staging.akadigital.net"

                return generator
            },
            completionHandler: { url in
                DispatchQueue.main.async {
                    isGenerating = false
                    self.inviteLink = url?.absoluteString ?? "Failed to generate invite link"
                }
            }
        )
    }
}

struct BankingActionButton: View {
    let title: String
    let icon: String

    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundColor(.blue)

            Text(title)
                .font(.caption)
                .foregroundColor(.black)
        }
        .frame(maxWidth: .infinity, minHeight: 80)
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(Color.blue, lineWidth: 1)
        )
    }
}
