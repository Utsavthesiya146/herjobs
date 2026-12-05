import SwiftUI

@main
struct HerJobsApp: App {
    var body: some Scene {
        WindowGroup {
            HerJobsContainerView()
                .ignoresSafeArea(.all)
        }
    }
}

private struct HerJobsContainerView: UIViewControllerRepresentable {
    func makeUIViewController(context: Context) -> HerJobsWebViewController {
        return HerJobsWebViewController()
    }

    func updateUIViewController(_ uiViewController: HerJobsWebViewController, context: Context) {
        // State is managed internally by HerJobsWebViewController
    }
}

