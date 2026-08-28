import SwiftUI
import FionaKit

@MainActor
final class ChatViewModel: ObservableObject {
    @Published var messages: [ChatMessage] = [
        ChatMessage(role: .assistant,
                    text: "Hi Omar! I'm FIONA, your AI financial assistant. How can I help you today? 😊")
    ]
    @Published var draft = ""
    @Published var isThinking = false

    func send(_ text: String, advisor: any AdvisorService) async {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }

        messages.append(ChatMessage(role: .user, text: trimmed))
        draft = ""
        isThinking = true
        defer { isThinking = false }

        do {
            let reply = try await advisor.reply(to: trimmed, history: messages)
            messages.append(ChatMessage(role: .assistant, text: reply))
        } catch {
            messages.append(
                ChatMessage(role: .assistant,
                            text: "I couldn't reach my reasoning service just now. Please try again.")
            )
        }
    }
}

struct ChatView: View {
    @EnvironmentObject private var environment: AppEnvironment
    @StateObject private var model = ChatViewModel()
    @FocusState private var isInputFocused: Bool

    var body: some View {
        ScrollViewReader { proxy in
            ScrollView {
                LazyVStack(spacing: 14) {
                    ForEach(model.messages) { message in
                        ChatBubble(message: message).id(message.id)
                    }

                    if model.isThinking {
                        TypingIndicator()
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .id("typing")
                    }

                    if let last = model.messages.last,
                       last.role == .assistant,
                       last.text.contains("dining out") {
                        ChatInsightCard(
                            title: "Dining Out Spending",
                            amount: BudgetEngine.spendByCategory(MockData.transactions)[.dining] ?? .zero,
                            changePercent: -15,
                            comparison: "vs last month"
                        )
                    }

                    if model.messages.count == 1 {
                        suggestions
                    }
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 16)
            }
            .onChange(of: model.messages.count) {
                withAnimation {
                    proxy.scrollTo(model.messages.last?.id, anchor: .bottom)
                }
            }
        }
        .safeAreaInset(edge: .bottom, spacing: 0) { inputBar }
        .screenBackground()
        .navigationTitle("Ask FIONA")
        .navigationBarTitleDisplayMode(.inline)
    }

    private var suggestions: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Try asking")
                .font(.system(size: 12, weight: .semibold))
                .foregroundStyle(Theme.textTertiary)
                .padding(.top, 8)
            ForEach(environment.advisor.suggestedPrompts(), id: \.self) { prompt in
                Button {
                    Task { await model.send(prompt, advisor: environment.advisor) }
                } label: {
                    Text(prompt)
                        .font(.system(size: 14))
                        .foregroundStyle(Theme.primary)
                        .padding(.horizontal, 14)
                        .padding(.vertical, 10)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(Theme.surface)
                        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                }
                .buttonStyle(.plain)
            }
        }
    }

    private var inputBar: some View {
        HStack(spacing: 10) {
            HStack(spacing: 8) {
                TextField("Ask anything about your finances...", text: $model.draft, axis: .vertical)
                    .font(.system(size: 14))
                    .lineLimit(1...4)
                    .focused($isInputFocused)
                Image(systemName: "mic")
                    .font(.system(size: 15))
                    .foregroundStyle(Theme.textTertiary)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .background(Theme.surfaceAlt)
            .clipShape(Capsule())

            Button {
                Task { await model.send(model.draft, advisor: environment.advisor) }
            } label: {
                Image(systemName: canSend ? "arrow.up" : "mic.fill")
                    .font(.system(size: 15, weight: .bold))
                    .foregroundStyle(.white)
                    .frame(width: 42, height: 42)
                    .background(Theme.primary)
                    .clipShape(Circle())
            }
            .disabled(!canSend)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
        .background(Theme.surface)
    }

    private var canSend: Bool {
        !model.draft.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && !model.isThinking
    }
}

struct ChatBubble: View {
    var message: ChatMessage

    private var isUser: Bool { message.role == .user }

    var body: some View {
        HStack(alignment: .top, spacing: 8) {
            if isUser { Spacer(minLength: 50) }

            if !isUser { MascotView(size: 28) }

            Text(message.text)
                .font(.system(size: 14))
                .foregroundStyle(isUser ? .white : Theme.textPrimary)
                .padding(.horizontal, 14)
                .padding(.vertical, 11)
                .background(isUser ? Theme.primary : Theme.surface)
                .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                .textSelection(.enabled)

            if !isUser { Spacer(minLength: 50) }
        }
    }
}

/// Inline data card the advisor can attach to an answer, matching the
/// "Dining Out Spending" card in the mockup.
struct ChatInsightCard: View {
    var title: String
    var amount: Money
    var changePercent: Double
    var comparison: String

    var body: some View {
        VStack(alignment: .leading, spacing: 7) {
            Text(title)
                .font(.system(size: 12, weight: .semibold))
                .foregroundStyle(Theme.textSecondary)
            Text(amount.formattedWhole)
                .font(.system(size: 24, weight: .bold))
                .foregroundStyle(Theme.textPrimary)
            DeltaLabel(percent: changePercent, caption: comparison)
            Divider().padding(.vertical, 2)
            Text("View Breakdown")
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(Theme.primary)
                .frame(maxWidth: .infinity)
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Theme.surface)
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
        .padding(.leading, 36)
    }
}

struct TypingIndicator: View {
    @State private var phase = 0.0

    var body: some View {
        HStack(spacing: 8) {
            MascotView(size: 30)
            HStack(spacing: 4) {
                ForEach(0..<3) { index in
                    Circle()
                        .fill(Theme.textTertiary)
                        .frame(width: 7, height: 7)
                        .opacity(phase == Double(index) ? 1 : 0.35)
                }
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 13)
            .background(Theme.surface)
            .clipShape(Capsule())
        }
        .onAppear {
            withAnimation(.easeInOut(duration: 0.5).repeatForever()) { phase = 2 }
        }
    }
}
