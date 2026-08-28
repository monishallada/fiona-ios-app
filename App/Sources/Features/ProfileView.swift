import SwiftUI
import FionaKit
import LocalAuthentication

struct ProfileView: View {
    @EnvironmentObject private var environment: AppEnvironment
    @State private var profile: UserProfile?
    @AppStorage("biometricsEnabled") private var biometricsEnabled = false
    @AppStorage("twoFactorEnabled") private var twoFactorEnabled = false
    @State private var biometricMessage: String?

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                if let profile {
                    header(profile)
                    personalCard(profile)
                    preferencesCard(profile)
                }
                securityCard
                signOutButton
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
        }
        .screenBackground()
        .navigationTitle("Profile")
        .navigationBarTitleDisplayMode(.inline)
        .task { profile = try? await environment.profiles.profile() }
    }

    private func header(_ profile: UserProfile) -> some View {
        VStack(spacing: 10) {
            ZStack {
                Circle().fill(Theme.primary)
                Text(profile.initials)
                    .font(.system(size: 26, weight: .bold))
                    .foregroundStyle(.white)
            }
            .frame(width: 76, height: 76)
            Text(profile.fullName)
                .font(.system(size: 19, weight: .bold))
                .foregroundStyle(Theme.textPrimary)
            Text(profile.email)
                .font(.system(size: 13))
                .foregroundStyle(Theme.textSecondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 8)
    }

    private func personalCard(_ profile: UserProfile) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            cardTitle("Personal Information")
            row("Full Name", profile.fullName)
            Divider()
            row("Email", profile.email)
            Divider()
            row("Phone", profile.phone)
        }
        .cardStyle(padding: 0)
    }

    private func preferencesCard(_ profile: UserProfile) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            cardTitle("Preferences")
            row("Currency", "\(profile.currencyCode) ($)")
            Divider()
            row("Language", profile.language)
            Divider()
            NavigationLink(destination: NotificationsView()) {
                row("Notifications", "", showsChevron: true)
            }
            .buttonStyle(.plain)
        }
        .cardStyle(padding: 0)
    }

    private var securityCard: some View {
        VStack(alignment: .leading, spacing: 0) {
            cardTitle("Security")

            Toggle(isOn: $biometricsEnabled) {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Face ID / Touch ID")
                        .font(.system(size: 14))
                        .foregroundStyle(Theme.textPrimary)
                    Text(biometricMessage ?? "Unlock FIONA with biometrics")
                        .font(.system(size: 11))
                        .foregroundStyle(Theme.textTertiary)
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .onChange(of: biometricsEnabled) { _, isOn in
                if isOn { authenticate() }
            }

            Divider()

            Toggle(isOn: $twoFactorEnabled) {
                Text("Two-Factor Authentication")
                    .font(.system(size: 14))
                    .foregroundStyle(Theme.textPrimary)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)

            Divider()
            row("Change Password", "", showsChevron: true)
            Divider()
            row("Device Management", "", showsChevron: true)
        }
        .cardStyle(padding: 0)
    }

    /// Verifies the device can actually do biometrics before leaving the
    /// toggle on — otherwise the setting would claim a protection that isn't
    /// active. On the Simulator this typically reports unavailable.
    private func authenticate() {
        let context = LAContext()
        var error: NSError?
        guard context.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: &error) else {
            biometricsEnabled = false
            biometricMessage = "Biometrics unavailable on this device"
            return
        }
        context.evaluatePolicy(
            .deviceOwnerAuthenticationWithBiometrics,
            localizedReason: "Enable biometric unlock for FIONA"
        ) { success, _ in
            Task { @MainActor in
                biometricsEnabled = success
                biometricMessage = success ? "Enabled" : "Authentication failed"
            }
        }
    }

    private var signOutButton: some View {
        Button {
            withAnimation { environment.isAuthenticated = false }
        } label: {
            HStack(spacing: 8) {
                Image(systemName: "rectangle.portrait.and.arrow.right")
                Text("Log Out")
            }
            .font(.system(size: 15, weight: .semibold))
            .foregroundStyle(Theme.negative)
            .frame(maxWidth: .infinity)
            .frame(height: 50)
            .background(Theme.surface)
            .clipShape(RoundedRectangle(cornerRadius: Theme.controlRadius, style: .continuous))
        }
        .buttonStyle(.plain)
    }

    private func cardTitle(_ text: String) -> some View {
        Text(text)
            .font(.system(size: 12, weight: .semibold))
            .foregroundStyle(Theme.textTertiary)
            .padding(.horizontal, 16)
            .padding(.top, 14)
            .padding(.bottom, 6)
    }

    private func row(_ label: String, _ value: String, showsChevron: Bool = false) -> some View {
        HStack {
            Text(label)
                .font(.system(size: 14))
                .foregroundStyle(Theme.textPrimary)
            Spacer()
            Text(value)
                .font(.system(size: 14))
                .foregroundStyle(Theme.textSecondary)
            if showsChevron {
                Image(systemName: "chevron.right")
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundStyle(Theme.textTertiary)
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 13)
        .contentShape(Rectangle())
    }
}
