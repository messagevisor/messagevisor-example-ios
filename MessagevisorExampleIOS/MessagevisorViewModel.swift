import Combine
import Foundation
import Messagevisor
import MessagevisorICU

@MainActor
final class MessagevisorViewModel: ObservableObject {
    @Published private(set) var isLoading = false
    @Published private(set) var errorMessage: String?
    @Published private(set) var locale = ""
    @Published private(set) var target = ""
    @Published private(set) var signIn = ""
    @Published private(set) var home = ""
    @Published private(set) var contact = ""

    private let datafileURL = URL(
        string: "https://messagevisor-example-cloudflare-pages.pages.dev/production/messagevisor-mobile-en-US.json"
    )!
    private var m: Messagevisor?

    func load() {
        guard !isLoading else {
            return
        }

        isLoading = true
        errorMessage = nil

        URLSession.shared.dataTask(with: datafileURL) { [weak self] data, response, error in
            guard let self else {
                return
            }

            if let error {
                Task { @MainActor in
                    self.showError(error.localizedDescription)
                }
                return
            }

            guard
                let response = response as? HTTPURLResponse,
                (200..<300).contains(response.statusCode),
                let data
            else {
                Task { @MainActor in
                    self.showError("The datafile request failed.")
                }
                return
            }

            do {
                let datafile = try DatafileContent.fromData(data)
                let loadedM = createMessagevisor(
                    MessagevisorOptions(
                        datafile: datafile,
                        timeZone: "America/New_York",
                        modules: [createICUModule()]
                    )
                )
                do {
                    let closingTime = ISO8601DateFormatter().date(
                        from: "2026-08-02T21:30:00Z"
                    )!
                    let signIn = try loadedM.translate("auth.signin")
                    let home = try loadedM.translate("nav.home")
                    let contact = try loadedM.translate(
                        "nav.contact",
                        values: ["closingTime": .date(closingTime)]
                    )

                    Task { @MainActor in
                        await self.replaceInstance(with: loadedM)
                        self.locale = loadedM.getLocale() ?? "n/a"
                        self.target = datafile.target
                        self.signIn = signIn
                        self.home = home
                        self.contact = contact
                        self.isLoading = false
                    }
                } catch {
                    Task {
                        try? await loadedM.close()
                    }
                    throw error
                }
            } catch {
                Task { @MainActor in
                    self.showError("Could not evaluate the Messagevisor datafile.")
                }
            }
        }.resume()
    }

    func close() {
        let current = m
        m = nil
        Task {
            try? await current?.close()
        }
    }

    private func replaceInstance(with next: Messagevisor) async {
        try? await m?.close()
        m = next
    }

    private func showError(_ message: String) {
        isLoading = false
        errorMessage = message
    }
}
