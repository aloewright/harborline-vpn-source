import SwiftUI

struct NetworkWarningBanner: View {
    var body: some View {
        HStack(alignment: .center, spacing: 10) {
            Image(systemName: "exclamationmark.triangle.fill")
                .foregroundColor(.yellow)
                .font(.custom("Nunito-Regular", size: 20))

            VStack(alignment: .leading, spacing: 4) {
                Text("Network Issues")
                    .font(.custom("Nunito-SemiBold", size: 15))
                    .foregroundColor(Color("TextPrimary"))

                Text("You're currently offline. The tunnel will reconnect once your network is stable.")
                    .font(.custom("Nunito-Regular", size: 13))
                    .foregroundColor(Color("TextSecondary"))
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(12)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color.yellow.opacity(0.1))
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(Color.yellow.opacity(0.3), lineWidth: 1)
                )
        )
        .padding(.horizontal, 24)
    }
}
