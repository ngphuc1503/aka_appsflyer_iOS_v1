import SwiftUI

struct InviteView: View {

    let deepLinkData: [String: Any]
    @Environment(\.dismiss) var dismiss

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
                VStack(alignment: .leading, spacing: 16) {

                    if let inviter = deepLinkData["deep_link_sub2"] as? String {
                        Text("You were invited by")
                            .font(.subheadline)
                            .foregroundColor(.black)
                            .frame(maxWidth: .infinity, alignment: .center)

                        Text(inviter)
                            .font(.largeTitle)
                            .fontWeight(.bold)
                            .multilineTextAlignment(.center)
                            .frame(maxWidth: .infinity)
                            .foregroundColor(.black)
                    }

                    Divider().padding(.vertical, 8)

                    Text("Invite Link Parameters")
                        .font(.headline)
                        .foregroundColor(.black)

                    // Hiển thị toàn bộ params
                    ForEach(deepLinkData.keys.sorted(), id: \.self) { key in
                        if let value = deepLinkData[key] {
                            HStack(alignment: .top, spacing: 12) {

                                Text(key)
                                    .font(.subheadline)
                                    .fontWeight(.semibold)
                                    .frame(width: 140, alignment: .leading)
                                    .foregroundColor(.black)

                                Text("\(value)")
                                    .font(.subheadline)
                                    .multilineTextAlignment(.leading)
                                    .foregroundColor(.black)
                            }
                            .padding(.vertical, 4)
                        }
                    }

                    Spacer(minLength: 40)
                }
                .padding()
            }
        }
        .background(Color.white)
    }
}
