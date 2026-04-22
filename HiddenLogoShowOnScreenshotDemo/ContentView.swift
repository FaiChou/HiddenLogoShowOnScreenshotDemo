//
//  ContentView.swift
//  HiddenLogoShowOnScreenshotDemo
//
//  Created by FaiChou on 2026/4/22.
//

import SwiftUI
import UIKit

struct ContentView: View {
    var body: some View {
        ScrollView {
            VStack(spacing: 18) {
                HeaderCard()
                GrokCard()
                MarketCard()
            }
            .padding(18)
        }
        .background(Color(.systemGroupedBackground))
    }
}

private struct HeaderCard: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            HStack(alignment: .top, spacing: 12) {
                ZStack {
                    Circle()
                        .fill(.linearGradient(
                            colors: [.cyan, .indigo],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ))

                    Text("F")
                        .font(.title2.weight(.bold))
                        .foregroundStyle(.white)
                }
                .frame(width: 50, height: 50)

                VStack(alignment: .leading, spacing: 4) {
                    Text("Fai Chou")
                        .font(.headline)

                    Text("@faichou_zh")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }

                Spacer(minLength: 12)

                ScreenshotSwappingView {
                    WatermarkCapsule(text: "X.com", systemImage: "xmark")
                } visibleContent: {
                    FollowButton()
                }
                .frame(width: 90, height: 36)
            }

            Text("This top-right control is a normal Follow button on screen. The saved screenshot reveals the layer behind it.")
                .font(.title3.weight(.semibold))
                .fixedSize(horizontal: false, vertical: true)

            HStack(spacing: 18) {
                Label("18K", systemImage: "bubble.left")
                Label("42K", systemImage: "arrow.2.squarepath")
                Label("128K", systemImage: "heart")
                Label("Share", systemImage: "square.and.arrow.up")
            }
            .font(.footnote.weight(.medium))
            .foregroundStyle(.secondary)
        }
        .padding(18)
        .background(.background, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
    }
}

private struct GrokCard: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 10) {
                ScreenshotSwappingView {
                    LogoSquare(title: "G", subtitle: "grok")
                } visibleContent: {
                    Image(systemName: "sidebar.left")
                        .font(.system(size: 17, weight: .semibold))
                        .foregroundStyle(.primary)
                        .frame(width: 38, height: 38)
                        .background(.thinMaterial, in: Circle())
                }
                .frame(width: 38, height: 38)

                Spacer()

                Image(systemName: "ellipsis")
                    .font(.headline)
                    .foregroundStyle(.secondary)
            }

            Text("Ask anything")
                .font(.title2.weight(.bold))

            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .fill(Color(.secondarySystemGroupedBackground))
                .frame(height: 86)
                .overlay(alignment: .leading) {
                    Text("What changed in the captured frame?")
                        .foregroundStyle(.secondary)
                        .padding(.horizontal, 16)
                }
        }
        .padding(18)
        .background(.background, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
    }
}

private struct MarketCard: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 12) {
                VStack(alignment: .leading, spacing: 5) {
                    Text("Presidential Election Winner")
                        .font(.headline)

                    Text("$128,540,920 Vol.")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }

                Spacer()

                ScreenshotSwappingView {
                    WatermarkCapsule(text: "Polymarket", systemImage: "p.circle.fill")
                } visibleContent: {
                    Text("Trade")
                        .font(.subheadline.weight(.bold))
                        .foregroundStyle(.white)
                        .padding(.horizontal, 16)
                        .frame(height: 34)
                        .background(.blue, in: Capsule())
                }
                .frame(width: 118, height: 34)
            }

            VStack(spacing: 10) {
                MarketRow(name: "Candidate A", price: "52%")
                MarketRow(name: "Candidate B", price: "45%")
            }
        }
        .padding(18)
        .background(.background, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
    }
}

private struct MarketRow: View {
    let name: String
    let price: String

    var body: some View {
        HStack {
            Text(name)
                .font(.subheadline.weight(.semibold))

            Spacer()

            Text(price)
                .font(.subheadline.monospacedDigit().weight(.bold))
                .foregroundStyle(.blue)
        }
        .padding(12)
        .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 12))
    }
}

private struct ScreenshotSwappingView<CapturedContent: View, VisibleContent: View>: View {
    @ViewBuilder var capturedContent: CapturedContent
    @ViewBuilder var visibleContent: VisibleContent

    var body: some View {
        ZStack {
            capturedContent
            SecureHostedView {
                visibleContent
            }
        }
    }
}

private struct SecureHostedView<Content: View>: UIViewRepresentable {
    let content: Content

    init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }

    func makeUIView(context: Context) -> SecureHostingContainerView {
        let view = SecureHostingContainerView()
        view.set(rootView: content)
        return view
    }

    func updateUIView(_ uiView: SecureHostingContainerView, context: Context) {
        uiView.set(rootView: content)
    }
}

private final class SecureHostingContainerView: UIView {
    private let secureTextField = UITextField()
    private var hostingController: UIHostingController<AnyView>?
    private weak var secureCanvasView: UIView?

    override init(frame: CGRect) {
        super.init(frame: frame)
        configureSecureTextField()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        configureSecureTextField()
    }

    func set<Content: View>(rootView: Content) {
        let erasedRootView = AnyView(rootView)

        if let hostingController {
            hostingController.rootView = erasedRootView
            return
        }

        let hostingController = UIHostingController(rootView: erasedRootView)
        hostingController.view.backgroundColor = .clear
        hostingController.view.translatesAutoresizingMaskIntoConstraints = false
        hostingController.view.isUserInteractionEnabled = false

        let canvasView = secureCanvasView ?? makeFallbackCanvasView()
        canvasView.addSubview(hostingController.view)

        NSLayoutConstraint.activate([
            hostingController.view.leadingAnchor.constraint(equalTo: canvasView.leadingAnchor),
            hostingController.view.trailingAnchor.constraint(equalTo: canvasView.trailingAnchor),
            hostingController.view.topAnchor.constraint(equalTo: canvasView.topAnchor),
            hostingController.view.bottomAnchor.constraint(equalTo: canvasView.bottomAnchor)
        ])

        self.hostingController = hostingController
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        secureTextField.frame = bounds
        secureCanvasView?.frame = bounds
    }

    private func configureSecureTextField() {
        backgroundColor = .clear
        clipsToBounds = false

        secureTextField.backgroundColor = .clear
        secureTextField.borderStyle = .none
        secureTextField.isSecureTextEntry = true
        secureTextField.isUserInteractionEnabled = false
        secureTextField.text = " "
        secureTextField.textColor = .clear
        secureTextField.tintColor = .clear
        secureTextField.translatesAutoresizingMaskIntoConstraints = false

        addSubview(secureTextField)

        NSLayoutConstraint.activate([
            secureTextField.leadingAnchor.constraint(equalTo: leadingAnchor),
            secureTextField.trailingAnchor.constraint(equalTo: trailingAnchor),
            secureTextField.topAnchor.constraint(equalTo: topAnchor),
            secureTextField.bottomAnchor.constraint(equalTo: bottomAnchor)
        ])

        secureTextField.layoutIfNeeded()
        secureCanvasView = findSecureCanvas(in: secureTextField)
        secureCanvasView?.backgroundColor = .clear
        secureCanvasView?.clipsToBounds = false
        secureCanvasView?.isUserInteractionEnabled = false
    }

    private func makeFallbackCanvasView() -> UIView {
        if let canvasView = findSecureCanvas(in: secureTextField) {
            secureCanvasView = canvasView
            return canvasView
        }

        // If UIKit changes its private hierarchy, the demo still renders normally,
        // but capture hiding may no longer be active until the lookup is updated.
        let fallbackView = UIView()
        fallbackView.backgroundColor = .clear
        fallbackView.translatesAutoresizingMaskIntoConstraints = false
        secureTextField.addSubview(fallbackView)

        NSLayoutConstraint.activate([
            fallbackView.leadingAnchor.constraint(equalTo: leadingAnchor),
            fallbackView.trailingAnchor.constraint(equalTo: trailingAnchor),
            fallbackView.topAnchor.constraint(equalTo: topAnchor),
            fallbackView.bottomAnchor.constraint(equalTo: bottomAnchor)
        ])

        secureCanvasView = fallbackView
        return fallbackView
    }

    private func findSecureCanvas(in view: UIView) -> UIView? {
        let candidates = view.subviews.flatMap { [$0] + $0.allSubviews }

        return firstSubview(in: candidates, matching: "Canvas")
            ?? firstSubview(in: candidates, matching: "ContentView")
            ?? candidates.first
    }

    private func firstSubview(in candidates: [UIView], matching namePart: String) -> UIView? {
        candidates.first { subview in
            String(describing: type(of: subview)).contains(namePart)
        }
    }
}

private extension UIView {
    var allSubviews: [UIView] {
        subviews.flatMap { [$0] + $0.allSubviews }
    }
}

private struct FollowButton: View {
    var body: some View {
        Text("Follow")
            .font(.subheadline.weight(.bold))
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(.black, in: Capsule())
    }
}

private struct WatermarkCapsule: View {
    let text: String
    let systemImage: String

    var body: some View {
        HStack(spacing: 6) {
            Image(systemName: systemImage)
                .font(.caption.weight(.bold))

            Text(text)
                .font(.caption.weight(.bold))
                .lineLimit(1)
                .minimumScaleFactor(0.7)
        }
        .foregroundStyle(.primary)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color(.secondarySystemGroupedBackground), in: Capsule())
    }
}

private struct LogoSquare: View {
    let title: String
    let subtitle: String

    var body: some View {
        VStack(spacing: 0) {
            Text(title)
                .font(.system(size: 16, weight: .heavy, design: .rounded))

            Text(subtitle)
                .font(.system(size: 7, weight: .bold, design: .rounded))
        }
        .foregroundStyle(.white)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(.black, in: RoundedRectangle(cornerRadius: 10, style: .continuous))
    }
}
