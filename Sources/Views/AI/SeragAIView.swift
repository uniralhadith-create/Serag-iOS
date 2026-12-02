import SwiftUI
import UIKit

public struct SeragAIView: View {
    @Environment(AppState.self) private var appState
    @Environment(\.colorScheme) private var colorScheme
    private let service = SeragAIService.shared

    public let initialPrompt: String?
    @State private var inputText = ""
    @State private var selectedTask = "chat"
    @State private var didSendInitial = false

    private let modes: [(id: String, title: String)] = [
        ("chat", "مساعد سراج"),
        ("dua", "صانع الدعاء"),
        ("tafsir", "تفسير وشرح")
    ]

    public var body: some View {
        let palette = SeragPalette.resolve(for: colorScheme)

        ZStack {
            SeragAmbientBackground()

            VStack(spacing: 10) {
                HStack(spacing: 8) {
                    ForEach(modes, id: \.id) { mode in
                        Button {
                            selectedTask = mode.id
                        } label: {
                            Text(mode.title)
                                .font(SeragFont.caption(12))
                                .foregroundStyle(selectedTask == mode.id ? palette.gold : palette.secondaryText)
                                .padding(.horizontal, 13)
                                .padding(.vertical, 7)
                                .seragGlassPill(isSelected: selectedTask == mode.id)
                        }
                        .buttonStyle(.plain)
                    }
                    Spacer()
                }
                .padding(.horizontal, 16)

                ScrollView {
                    LazyVStack(spacing: 12) {
                        if service.messages.isEmpty {
                            VStack(spacing: 12) {
                                Image(systemName: "sparkles")
                                    .font(.system(size: 40))
                                    .foregroundStyle(palette.gold)
                                Text("مرحبًا بك في مساعد سِراجًا مُنِيرًا الذكي")
                                    .font(SeragFont.headline(17))
                                    .foregroundStyle(palette.primaryText)
                                Text("اسأل عن تفسير آية، أو شرح حديث، أو اطلب دعاءً جامعًا.")
                                    .font(SeragFont.caption(13))
                                    .foregroundStyle(palette.mutedText)
                                    .multilineTextAlignment(.center)
                            }
                            .padding(24)
                            .seragGlassCard(cornerRadius: 24)
                        }

                        ForEach(service.messages) { msg in
                            HStack {
                                if msg.isUser { Spacer(minLength: 40) }
                                VStack(alignment: .leading, spacing: 6) {
                                    Text(msg.text)
                                        .font(SeragFont.body(15))
                                        .foregroundStyle(palette.primaryText)
                                        .lineSpacing(5)
                                        .textSelection(.enabled)
                                    if !msg.isUser {
                                        Button {
                                            UIPasteboard.general.string = msg.text
                                            appState.showToast("تم نسخ الرد")
                                        } label: {
                                            Label("نسخ", systemImage: "doc.on.doc")
                                                .font(SeragFont.caption(11))
                                                .foregroundStyle(palette.gold)
                                        }
                                        .buttonStyle(.plain)
                                    }
                                }
                                .padding(14)
                                .seragGlassCard(cornerRadius: 20)
                                if !msg.isUser { Spacer(minLength: 40) }
                            }
                        }

                        if service.isGenerating {
                            HStack(spacing: 10) {
                                ProgressView().tint(palette.gold)
                                Text("جارٍ صياغة الإجابة...")
                                    .font(SeragFont.caption(13))
                                    .foregroundStyle(palette.mutedText)
                                Spacer()
                            }
                            .padding(14)
                            .seragGlassCard(cornerRadius: 18)
                        }

                        if let err = service.errorMessage {
                            Text(err)
                                .font(SeragFont.caption(12))
                                .foregroundStyle(.red)
                                .padding(12)
                                .seragGlassCard(cornerRadius: 16)
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.bottom, 20)
                }

                HStack(spacing: 10) {
                    TextField("اكتب سؤالك أو اطلب دعاءً...", text: $inputText, axis: .vertical)
                        .lineLimit(1...4)
                        .font(SeragFont.body(15))
                        .padding(.horizontal, 14)
                        .padding(.vertical, 10)
                        .seragGlassPill(isSelected: false)

                    Button {
                        let q = inputText
                        inputText = ""
                        Task { await service.sendMessage(q, taskHint: selectedTask) }
                    } label: {
                        Image(systemName: "arrow.up")
                            .font(.headline.bold())
                            .foregroundStyle(Color(hex: "#1A0E08"))
                            .frame(width: 42, height: 42)
                            .background(Circle().fill(palette.goldGradient))
                    }
                    .buttonStyle(.plain)
                    .disabled(inputText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || service.isGenerating)
                }
                .padding(.horizontal, 16)
                .padding(.bottom, 14)
            }
        }
        .navigationTitle("سِراج الذكي")
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button("مسح") { service.clearConversation() }
                    .foregroundStyle(palette.gold)
            }
        }
        .task {
            if !didSendInitial, let prompt = initialPrompt, !prompt.isEmpty {
                didSendInitial = true
                await service.sendMessage(prompt, taskHint: selectedTask)
            }
        }
    }
}
