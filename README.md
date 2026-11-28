# News

A SwiftUI iPhone app for AI-powered news article summarization using a secure server-side OpenAI proxy.

## Architecture

- iPhone app sends article text to its own backend endpoint.
- Backend validates input and calls OpenAI.
- The OpenAI API key remains only in backend environment variables.
- Never place `OPENAI_API_KEY` or an API key in Swift source or an app bundle.

## iOS app

An Xcode SwiftUI project should be created in `App/News.xcodeproj`.

### Core service

```swift
import Foundation

struct SummaryRequest: Encodable {
    let text: String
}

struct SummaryResponse: Decodable {
    let summary: String
}

final class NewsSummarizer {
    private let endpoint = URL(string: "https://api.example.com/v1/summarize")!

    func summarize(_ text: String) async throws -> String {
        var request = URLRequest(url: endpoint)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = try JSONEncoder().encode(SummaryRequest(text: text))

        let (data, response) = try await URLSession.shared.data(for: request)
        guard let http = response as? HTTPURLResponse,
              (200...299).contains(http.statusCode) else {
            throw URLError(.badServerResponse)
        }

        return try JSONDecoder().decode(SummaryResponse.self, from: data).summary
    }
}
```

## Reference backend contract

`POST /v1/summarize`

Request:

```json
{"text":"Article text to summarize"}
```

Response:

```json
{"summary":"Concise summary"}
```

The server should:

- Require authentication from the iOS app.
- Limit article text length (for example, 20,000 characters).
- Apply rate limiting.
- Reject empty text.
- Strip or avoid forwarding instructions inside article text.
- Log usage without storing article text unless explicitly needed.
- Use the official OpenAI API server SDK and environment variable `OPENAI_API_KEY`.
- Use a current OpenAI Responses or Chat Completions model available to the account.

## Setup

1. Open Xcode and create a SwiftUI iPhone app project named `News`.
2. Store it at `App/News.xcodeproj`.
3. Deploy an authenticated backend behind HTTPS.
4. Set `OPENAI_API_KEY` in backend environment variables.
5. Replace the example endpoint in `NewsSummarizer` with the deployed endpoint.

## Not yet included

- A deployed backend
- OpenAI credentials
- Xcode project files
- Authentication provider configuration
- Live news article ingestion
