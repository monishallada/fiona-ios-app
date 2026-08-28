import SwiftUI
import FionaKit

struct ConnectBankView: View {
    @State private var query = ""

    private let banks: [(String, String)] = [
        ("Chase", "117ACA"),
        ("Bank of America", "E31837"),
        ("Wells Fargo", "D71E28"),
        ("Citi", "056DAE"),
        ("US Bank", "0C2074"),
        ("Capital One", "004977"),
        ("PNC", "F58025"),
        ("Truist", "702F8A")
    ]

    private var filtered: [(String, String)] {
        query.isEmpty ? banks : banks.filter { $0.0.localizedCaseInsensitiveContains(query) }
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 18) {
                VStack(spacing: 10) {
                    IconBadge(systemName: "lock.fill", color: Theme.primary, size: 62)
                    Text("Secure. Private. Safe.")
                        .font(.system(size: 17, weight: .bold))
                        .foregroundStyle(Theme.textPrimary)
                    Text("FIONA uses bank-level encryption to keep your data secure.")
                        .font(.system(size: 13))
                        .foregroundStyle(Theme.textSecondary)
                        .multilineTextAlignment(.center)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 20)

                HStack(spacing: 8) {
                    Image(systemName: "magnifyingglass")
                        .foregroundStyle(Theme.textTertiary)
                    TextField("Search for your bank", text: $query)
                        .font(.system(size: 15))
                }
                .padding(.horizontal, 14)
                .padding(.vertical, 12)
                .background(Theme.surface)
                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))

                SectionHeader("Popular Banks")

                VStack(spacing: 0) {
                    ForEach(Array(filtered.enumerated()), id: \.element.0) { index, bank in
                        NavigationLink(destination: ConnectInstitutionView(name: bank.0, brandHex: bank.1)) {
                            HStack(spacing: 12) {
                                ZStack {
                                    Circle().fill(Color(hex: bank.1))
                                    Text(bank.0.prefix(1))
                                        .font(.system(size: 14, weight: .bold))
                                        .foregroundStyle(.white)
                                }
                                .frame(width: 34, height: 34)
                                Text(bank.0)
                                    .font(.system(size: 15))
                                    .foregroundStyle(Theme.textPrimary)
                                Spacer()
                                Image(systemName: "chevron.right")
                                    .font(.system(size: 11, weight: .semibold))
                                    .foregroundStyle(Theme.textTertiary)
                            }
                            .padding(.vertical, 12)
                        }
                        .buttonStyle(.plain)
                        if index < filtered.count - 1 { Divider().padding(.leading, 46) }
                    }
                }
                .cardStyle(padding: 14)

                Text("More banks coming soon")
                    .font(.system(size: 12))
                    .foregroundStyle(Theme.textTertiary)
            }
            .padding(.horizontal, 16)
            .padding(.bottom, 24)
        }
        .screenBackground()
        .navigationTitle("Connect Your Bank")
        .navigationBarTitleDisplayMode(.inline)
    }
}

/// Institution sign-in screen, laid out to match the design mockup.
///
/// This form is inert: it is pre-filled with demo values, validates nothing,
/// transmits nothing, and stores nothing. It exists so the flow can be
/// reviewed visually.
///
/// Before shipping, replace it with the Plaid Link SDK. Collecting a bank
/// username and password directly makes this app a credential-handling system
/// and is the pattern Link exists to avoid.
struct ConnectInstitutionView: View {
    var name: String
    var brandHex: String

    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var environment: AppEnvironment
    @State private var username = "omar@gmail.com"
    @State private var password = "demopassword"
    @State private var isPasswordVisible = false
    @State private var isConnecting = false
    @State private var isConnected = false

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                ZStack {
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .fill(Color(hex: brandHex))
                    Text(name.prefix(1))
                        .font(.system(size: 30, weight: .bold))
                        .foregroundStyle(.white)
                }
                .frame(width: 68, height: 68)
                .padding(.top, 20)

                Text(name)
                    .font(.system(size: 19, weight: .bold))
                    .foregroundStyle(Theme.textPrimary)

                Text("Enter your \(name) credentials to\nsecurely connect your account.")
                    .font(.system(size: 13))
                    .foregroundStyle(Theme.textSecondary)
                    .multilineTextAlignment(.center)

                VStack(alignment: .leading, spacing: 14) {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Username")
                            .font(.system(size: 12, weight: .medium))
                            .foregroundStyle(Theme.textSecondary)
                        TextField("Username", text: $username)
                            .font(.system(size: 14))
                            .textInputAutocapitalization(.never)
                            .autocorrectionDisabled()
                            .padding(.horizontal, 13)
                            .padding(.vertical, 12)
                            .background(Theme.surface)
                            .clipShape(RoundedRectangle(cornerRadius: 11, style: .continuous))
                            .overlay(
                                RoundedRectangle(cornerRadius: 11, style: .continuous)
                                    .stroke(Theme.separator, lineWidth: 1)
                            )
                    }

                    VStack(alignment: .leading, spacing: 6) {
                        Text("Password")
                            .font(.system(size: 12, weight: .medium))
                            .foregroundStyle(Theme.textSecondary)
                        HStack {
                            Group {
                                if isPasswordVisible {
                                    TextField("Password", text: $password)
                                } else {
                                    SecureField("Password", text: $password)
                                }
                            }
                            .font(.system(size: 14))
                            .textInputAutocapitalization(.never)
                            .autocorrectionDisabled()

                            Button {
                                isPasswordVisible.toggle()
                            } label: {
                                Image(systemName: isPasswordVisible ? "eye" : "eye.slash")
                                    .font(.system(size: 14))
                                    .foregroundStyle(Theme.textTertiary)
                            }
                        }
                        .padding(.horizontal, 13)
                        .padding(.vertical, 12)
                        .background(Theme.surface)
                        .clipShape(RoundedRectangle(cornerRadius: 11, style: .continuous))
                        .overlay(
                            RoundedRectangle(cornerRadius: 11, style: .continuous)
                                .stroke(Theme.separator, lineWidth: 1)
                        )
                    }
                }
                .padding(.top, 8)

                PrimaryButton(title: isConnecting ? "Connecting..." : "Continue") {
                    connect()
                }
                .disabled(isConnecting || isConnected)
                .padding(.top, 4)

                if isConnected {
                    HStack(spacing: 7) {
                        Image(systemName: "checkmark.circle.fill")
                            .foregroundStyle(Theme.positive)
                        Text("Connected to \(name)")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundStyle(Theme.textPrimary)
                    }
                }

                VStack(spacing: 4) {
                    Text("FIONA will never store your login")
                    Text("details. Read our security policy.")
                }
                .font(.system(size: 11))
                .foregroundStyle(Theme.textTertiary)
                .multilineTextAlignment(.center)

                Text("Demonstration only — this form is inert and connects nothing.")
                    .font(.system(size: 10))
                    .foregroundStyle(Theme.textTertiary.opacity(0.8))
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 30)
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 30)
        }
        .screenBackground()
        .navigationTitle("Connect to \(name)")
        .navigationBarTitleDisplayMode(.inline)
    }

    private func connect() {
        isConnecting = true
        Task {
            try? await Task.sleep(nanoseconds: 1_100_000_000)
            isConnecting = false
            isConnected = true
            environment.connectedInstitutions.append(name)
            try? await Task.sleep(nanoseconds: 800_000_000)
            dismiss()
        }
    }
}
