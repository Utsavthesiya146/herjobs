import SwiftUI

@main
struct HerJobsApp: App {
    private var hasStartUrlOverride: Bool {
        if let overrideStr = UserDefaults.standard.string(forKey: "startUrl"),
           let url = URL(string: overrideStr),
           url.host?.contains("herjobs.in") == true {
            return true
        }
        return false
    }

    var body: some Scene {
        WindowGroup {
            if hasStartUrlOverride {
                HerJobsLegacyWebContainer()
                    .ignoresSafeArea(.all)
            } else {
                HerJobsRootTabView()
            }
        }
    }
}

private struct HerJobsLegacyWebContainer: UIViewControllerRepresentable {
    func makeUIViewController(context: Context) -> HerJobsWebViewController {
        HerJobsWebViewController()
    }

    func updateUIViewController(_ uiViewController: HerJobsWebViewController, context: Context) {}
}
