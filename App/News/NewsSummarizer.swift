import Foundation

struct SummaryRequest: Codable {
    let text: String
}

struct SummaryResponse: Codable {
    let summary: String
}

final class NewsSummarizer {
    private let endpoint: URL

    init(endpoint: URL) {
        self.endpoint = endpoint
    }

    func summarize(_ text: String) async throws -> String {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else {
            throw NewsSummarizerError.emptyText
        }
        guard trimmed.count <= 20_000 else {
            throw NewsSummarizerError.textTooLong
        }

        var request = URLRequest(url: endpoint)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.timeoutInterval = 60
        request.httpBody = try JSONEncoder().encode(SummaryRequest(text: trimmed))

        let (data, response) = try await URLSession.shared.data(for: request)
        guard let http = response as? HTTPURLResponse,
              (200...299).contains(http.statusCode) else {
            throw NewsSummarizerError.badResponse
        }

        return try JSONDecoder().decode(SummaryResponse.self, from: data).summary
    }
}

enum NewsSummarizerError: LocalizedError {
    case emptyText
    case textTooLong
    case badResponse

    var errorDescription: String? {
        switch self {
        case .emptyText: return "Enter article text to summarize."
        case .textTooLong: return "Article text is too long."
        case .badResponse: return "The summarization service returned an error."
        }
    }
}
