import SwiftUI

struct DeeplinkView: View {

    let deepLinkData: [String: Any]?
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
                VStack(alignment: .leading, spacing: 12) {

                    Text("This is Deeplink View")
                        .font(.title)
                        .fontWeight(.bold)
                        .foregroundColor(.black)
                        .padding(.bottom, 8)

                    if let data = deepLinkData, !data.isEmpty {
                        ForEach(data.keys.sorted(), id: \.self) { key in
                            HStack(alignment: .top, spacing: 12) {

                                Text(key)
                                    .fontWeight(.semibold)
                                    .frame(width: 140, alignment: .leading)
                                    .foregroundColor(.black)

                                Text("\(String(describing: data[key]!))")
                                    .foregroundColor(.black)
                                    .multilineTextAlignment(.leading)
                            }
                            .padding(.vertical, 4)
                        }
                    } else {
                        Text("No deep link data")
                            .foregroundColor(.gray)
                    }
                }
                .padding()
            }
        }
        .background(Color.white)
    }
}

#Preview {
    DeeplinkView(
        deepLinkData: [
            "deep_link_value": "sample_value",
            "af_channel": "test"
        ]
    )
}
