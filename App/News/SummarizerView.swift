import SwiftUI

struct SummarizerView: View {
    @State private var articleText = ""
    @State private var summary = ""
    @State private var isLoading = false
    @State private var errorMessage: String?

    private let summarizer = NewsSummarizer(
        endpoint: URL(string: "https://api.example.com/v1/summarize")!
    )

    var body: some View {
        NavigationStack {
            Form {
                Section("Article") {
                    TextEditor(text: $articleText)
                        .frame(minHeight: 180)
                }

                Button("Summarize") {
                    Task { await summarize() }
                }
                .disabled(isLoading || articleText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)

                if isLoading {
                    ProgressView("Summarizing…")
                }

                if let errorMessage {
                    Section("Error") {
                        Text(errorMessage)
                            .foregroundStyle(.red)
                    }
                }

                if !summary.isEmpty {
                    Section("Summary") {
                        Text(summary)
                    }
                }
            }
            .navigationTitle("News Summary")
        }
    }

    private func summarize() async {
        isLoading = true
        errorMessage = nil
        summary = ""

        do {
            summary = try await summarizer.summarize(articleText)
        } catch {
            errorMessage = error.localizedDescription
        }

        isLoading = false
    }
}
