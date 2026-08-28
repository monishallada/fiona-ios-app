import SwiftUI
import FionaKit

struct WelcomeView: View {
    @EnvironmentObject private var environment: AppEnvironment

    private let benefits = [
        "Connect your accounts",
        "Get AI-powered insights",
        "Make better financial decisions"
    ]

    var body: some View {
        VStack(spacing: 0) {
            Spacer(minLength: 40)

            Text("F I O N A")
                .font(.system(size: 30, weight: .light))
                .tracking(2)
                .foregroundStyle(Theme.textPrimary)

            Text("Your AI financial support\nfor a smarter future.")
                .font(.system(size: 15))
                .foregroundStyle(Theme.textSecondary)
                .multilineTextAlignment(.center)
                .padding(.top, 12)

            MascotView(size: 190)
                .padding(.vertical, 32)

            VStack(alignment: .leading, spacing: 16) {
                ForEach(benefits, id: \.self) { benefit in
                    HStack(spacing: 12) {
                        Image(systemName: "checkmark.circle")
                            .font(.system(size: 18))
                            .foregroundStyle(Theme.primary)
                        Text(benefit)
                            .font(.system(size: 15))
                            .foregroundStyle(Theme.textPrimary)
                    }
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 44)

            Spacer(minLength: 32)

            VStack(spacing: 16) {
                PrimaryButton(title: "Get Started") {
                    withAnimation { environment.isAuthenticated = true }
                }
                Button("Log In") {
                    withAnimation { environment.isAuthenticated = true }
                }
                .font(.system(size: 16, weight: .medium))
                .foregroundStyle(Theme.primary)
            }
            .padding(.horizontal, 28)
            .padding(.bottom, 40)
        }
        .screenBackground()
    }
}

/// Placeholder for the FIONA duck mascot.
///
/// Drop the real illustration into Assets as "mascot" and this view picks it
/// up automatically; the layout does not change.
struct MascotView: View {
    var size: CGFloat
    var showsBackground: Bool = true

    var body: some View {
        Group {
            if UIImage(named: "mascot") != nil {
                Image("mascot")
                    .resizable()
                    .scaledToFit()
            } else {
                placeholder
            }
        }
        .frame(width: size, height: size)
    }

    @ViewBuilder
    private var placeholder: some View {
        if showsBackground {
            ZStack {
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [Color(hex: "7DD3FC"), Color(hex: "38BDF8")],
                            startPoint: .topLeading, endPoint: .bottomTrailing
                        )
                    )
                Image(systemName: "bird.fill")
                    .font(.system(size: size * 0.42, weight: .medium))
                    .foregroundStyle(.white)
            }
            .overlay(Circle().stroke(Color.white.opacity(0.7), lineWidth: size * 0.03))
            .shadow(color: Color(hex: "38BDF8").opacity(0.3), radius: 14, y: 6)
        } else {
            Image(systemName: "bird.fill")
                .font(.system(size: size * 0.62, weight: .medium))
                .foregroundStyle(Color(hex: "38BDF8"))
        }
    }
}
