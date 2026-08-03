import SwiftUI

struct ContentView: View {
    @StateObject private var viewModel = MessagevisorViewModel()

    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            Text("Messagevisor for iOS")
                .font(.largeTitle)
                .fontWeight(.bold)

            Text("Translations from a remotely loaded Messagevisor datafile.")
                .foregroundColor(.secondary)

            if viewModel.isLoading {
                ProgressView("Loading datafile…")
            } else if let errorMessage = viewModel.errorMessage {
                Text(errorMessage)
                    .foregroundColor(.red)

                Button("Try again", action: viewModel.load)
            } else {
                VStack(alignment: .leading, spacing: 12) {
                    row("Locale", viewModel.locale)
                    row("Target", viewModel.target)
                    Divider()
                    row("auth.signin", viewModel.signIn)
                    row("nav.home", viewModel.home)
                    row("nav.contact", viewModel.contact)
                }
                .padding()
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Color(.secondarySystemBackground))
                .cornerRadius(12)
            }

            Spacer()
        }
        .padding(24)
        .onAppear(perform: viewModel.load)
        .onDisappear(perform: viewModel.close)
    }

    private func row(_ label: String, _ value: String) -> some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(label)
                .font(.caption)
                .foregroundColor(.secondary)
            Text(value)
                .fontWeight(.semibold)
        }
    }
}
