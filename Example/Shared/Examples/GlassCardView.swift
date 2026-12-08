import Prefire
import SwiftUI

/// A list on a Liquid Glass card, the way a popover menu draws on iOS 26.
struct GlassCardView: View {
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                ForEach(1 ... 3, id: \.self) { chapter in
                    Text("Chapter \(chapter)")
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
            }
            .padding(24)
        }
        .background {
            if #available(iOS 26.0, *) {
                Color.clear
                    .glassEffect(.regular, in: .rect(cornerRadius: 32))
            }
        }
        .padding(20)
        .background(LinearGradient(colors: [.purple, .pink], startPoint: .top, endPoint: .bottom))
    }
}

#Preview("Glass card") {
    GlassCardView()
        .prefireEnabled()
}
