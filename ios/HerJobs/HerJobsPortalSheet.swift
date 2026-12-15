import SwiftUI
import PDFKit
import UIKit

struct HerJobsPortalSheet: View {
    let destination: PortalDestination
    @Environment(\.dismiss) private var dismiss
    @StateObject private var bridge = PortalBridge()

    var body: some View {
        NavigationView {
            PortalWebContainer(url: destination.url, bridge: bridge)
                .navigationTitle(destination.title)
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .navigationBarLeading) {
                        HStack(spacing: 14) {
                            Button(action: { bridge.controller?.navigateBack() }) {
                                Image(systemName: "chevron.backward")
                            }
                            Button(action: { bridge.controller?.navigateForward() }) {
                                Image(systemName: "chevron.forward")
                            }
                            Button(action: { bridge.controller?.reloadPage() }) {
                                Image(systemName: "arrow.clockwise")
                            }
                        }
                    }
                    ToolbarItem(placement: .navigationBarTrailing) {
                        Button("Done") {
                            dismiss()
                        }
                        .font(.system(size: 16, weight: .semibold))
                    }
                }
        }
        .navigationViewStyle(.stack)
        .accentColor(Color(red: 237 / 255, green: 45 / 255, blue: 123 / 255))
    }
}

private final class PortalBridge: ObservableObject {
    weak var controller: HerJobsWebViewController?
}

private struct PortalWebContainer: UIViewControllerRepresentable {
    let url: URL
    let bridge: PortalBridge

    func makeUIViewController(context: Context) -> HerJobsWebViewController {
        let vc = HerJobsWebViewController(initialURL: url, isModalPortal: true)
        bridge.controller = vc
        return vc
    }

    func updateUIViewController(_ uiViewController: HerJobsWebViewController, context: Context) {
        bridge.controller = uiViewController
    }
}

struct ShareSheetItem: Identifiable {
    let id = UUID()
    let items: [Any]
}

struct ActivityShareSheet: UIViewControllerRepresentable {
    let items: [Any]

    func makeUIViewController(context: Context) -> UIActivityViewController {
        let controller = UIActivityViewController(activityItems: items, applicationActivities: nil)
        if let popover = controller.popoverPresentationController {
            let rootView = UIApplication.shared.connectedScenes
                .compactMap { $0 as? UIWindowScene }
                .flatMap { $0.windows }
                .first(where: { $0.isKeyWindow })?
                .rootViewController?.view
            popover.sourceView = rootView
            if let rootView = rootView {
                popover.sourceRect = CGRect(x: rootView.bounds.midX, y: rootView.bounds.midY, width: 1, height: 1)
            }
            popover.permittedArrowDirections = []
        }
        return controller
    }

    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}

struct ResumePDFSheetItem: Identifiable {
    let id = UUID()
    let url: URL
}

struct ResumePDFPreviewSheet: View {
    let fileURL: URL
    @Environment(\.dismiss) private var dismiss
    @State private var showShare = false

    var body: some View {
        NavigationView {
            PDFKitRepresentable(url: fileURL)
                .navigationTitle("Resume PDF Preview")
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .navigationBarLeading) {
                        Button("Close") { dismiss() }
                    }
                    ToolbarItem(placement: .navigationBarTrailing) {
                        Button(action: { showShare = true }) {
                            Label("Share PDF", systemImage: "square.and.arrow.up")
                        }
                    }
                }
                .sheet(isPresented: $showShare) {
                    ActivityShareSheet(items: [fileURL])
                }
        }
        .navigationViewStyle(.stack)
        .accentColor(Color(red: 237 / 255, green: 45 / 255, blue: 123 / 255))
    }
}

private struct PDFKitRepresentable: UIViewRepresentable {
    let url: URL

    func makeUIView(context: Context) -> PDFView {
        let pdfView = PDFView()
        pdfView.autoScales = true
        pdfView.displayMode = .singlePageContinuous
        pdfView.displayDirection = .vertical
        pdfView.backgroundColor = UIColor.systemGroupedBackground
        pdfView.document = PDFDocument(url: url)
        return pdfView
    }

    func updateUIView(_ uiView: PDFView, context: Context) {
        if uiView.document == nil {
            uiView.document = PDFDocument(url: url)
        }
    }
}

