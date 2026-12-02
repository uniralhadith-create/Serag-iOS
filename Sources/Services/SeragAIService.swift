import Foundation
import Observation

@Observable
@MainActor
public final class SeragAIService {
    public static let shared = SeragAIService()

    public private(set) var messages: [AIMessage] = []
    public private(set) var isGenerating: Bool = false
    public var errorMessage: String?

    private let systemPrompt = """
    أنت مساعد «سِراجًا مُنِيرًا» الذكي التابع لمنظمة حديث الإسلامية.
    قدّم إجابات عربية فصيحة وميسّرة وموثّقة في القرآن الكريم والتفسير والسنة النبوية والأدعية المأثورة.
    عند طلب دعاء، اكتب دعاءً كاملًا مترابطًا يُختم بالصلاة على النبي ﷺ وكلمة «آمين» دون انقطاع.
    """

    private init() {}

    public func clearConversation() {
        messages.removeAll()
        errorMessage = nil
    }

    public func sendMessage(_ text: String, taskHint: String = "chat") async {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty, !isGenerating else { return }

        errorMessage = nil
        messages.append(AIMessage(isUser: true, text: trimmed, taskTag: taskHint))
        isGenerating = true
        defer { isGenerating = false }

        var apiMessages: [[String: String]] = [["role": "system", "content": systemPrompt]]
        for msg in messages.suffix(10) {
            apiMessages.append(["role": msg.isUser ? "user" : "assistant", "content": msg.text])
        }

        let customKey = PersistenceManager.loadCustomGroqKey()
        let endpoint: URL
        var body: [String: Any] = [
            "messages": apiMessages,
            "max_tokens": 2048,
            "temperature": 0.7
        ]

        if !customKey.isEmpty, let groqURL = URL(string: "https://api.groq.com/openai/v1/chat/completions") {
            endpoint = groqURL
            body["model"] = "llama-3.3-70b-versatile"
        } else if let seragURL = URL(string: "https://www.siraj-munira.com/api/ai") {
            endpoint = seragURL
            body["task"] = taskHint
        } else {
            return
        }

        var req = URLRequest(url: endpoint)
        req.httpMethod = "POST"
        req.timeoutInterval = 45
        req.setValue("application/json", forHTTPHeaderField: "Content-Type")
        if !customKey.isEmpty {
            req.setValue("Bearer \(customKey)", forHTTPHeaderField: "Authorization")
        }

        do {
            req.httpBody = try JSONSerialization.data(withJSONObject: body)
            let (data, resp) = try await URLSession.shared.data(for: req)
            guard let http = resp as? HTTPURLResponse, (200...299).contains(http.statusCode) else {
                throw URLError(.badServerResponse)
            }
            let reply = Self.extractReply(from: data) ?? "تعذّر استخلاص الرد، حاول مجددًا."
            messages.append(AIMessage(isUser: false, text: reply, taskTag: taskHint))
        } catch {
            errorMessage = "تعذّر الاتصال بخدمة سراج الذكية حاليًا. يمكنك المحاولة مجددًا أو إضافة مفتاح Groq في الإعدادات."
        }
    }

    private static func extractReply(from data: Data) -> String? {
        guard let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any] else { return nil }
        if let choices = json["choices"] as? [[String: Any]],
           let first = choices.first,
           let msg = first["message"] as? [String: Any],
           let content = msg["content"] as? String {
            return content.trimmingCharacters(in: .whitespacesAndNewlines)
        }
        if let direct = json["reply"] as? String ?? json["content"] as? String {
            return direct.trimmingCharacters(in: .whitespacesAndNewlines)
        }
        return nil
    }
}
