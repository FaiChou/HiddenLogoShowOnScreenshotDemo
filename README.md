# HiddenLogoShowOnScreenshotDemo

A SwiftUI + UIKit demonstration of the **screenshot-reveal watermark** technique: a logo that is invisible during normal use but appears automatically whenever the screen is captured or recorded.

---

## How It Looks

The screenshots below, taken from apps like X (formerly Twitter) and Grok, illustrate the effect. On the left is what a user sees on-screen; on the right is what the saved screenshot contains — the watermark/logo is revealed only in the captured image.

![Screenshot-reveal watermark as seen in X and Grok](https://github.com/user-attachments/assets/4e00460d-a8cb-401c-a8d9-540087d29958)

Notice how:
- The **Follow** button on X's post page becomes the **X.com** brand capsule in a screenshot.
- The **hamburger menu icon** in Grok's header becomes the **Grok logo** in a screenshot.
- The **Trade** button on Polymarket becomes the **Polymarket** brand capsule in a screenshot.

---

## How It Works

iOS refuses to capture the contents of a `UITextField` whose `isSecureTextEntry` is `true`. When the system takes a screenshot or starts a screen recording, it blanks out the *secure canvas* — the private `UIView` that UIKit uses to render the text field's content.

This project exploits that behaviour:

```
┌─────────────────────────────────────┐
│         SecureHostingContainerView  │
│                                     │
│  ┌──────────────────────────────┐   │
│  │  UITextField                 │   │  ← isSecureTextEntry = true
│  │  ┌────────────────────────┐  │   │
│  │  │  secure canvas (UIKit) │  │   │  ← blanked by system on capture
│  │  │  ┌──────────────────┐  │  │   │
│  │  │  │  Visible UI      │  │  │   │  ← Follow button / hamburger icon
│  │  │  │  (UIHostingCtrl) │  │  │   │
│  │  │  └──────────────────┘  │  │   │
│  │  └────────────────────────┘  │   │
│  └──────────────────────────────┘   │
│                                     │
│  ┌──────────────────────────────┐   │
│  │  Captured-only content       │   │  ← X.com capsule / Grok logo
│  │  (drawn behind secure canvas)│   │
│  └──────────────────────────────┘   │
└─────────────────────────────────────┘
```

1. **Captured-only layer** — your watermark or brand logo is placed at the bottom of the `ZStack`. It is always rendered but hidden beneath the UI element on top.
2. **Secure canvas** — a `UITextField` with `isSecureTextEntry = true` is embedded in the hierarchy. UIKit inserts a private *canvas* view as a subview of the text field; that canvas is what the OS blacks-out during capture.
3. **Visible UI** — the actual interactive control (Follow button, menu icon, Trade button …) is placed inside a `UIHostingController` whose root view is attached *as a child of the secure canvas*. On screen it renders normally; in a screenshot it is wiped away, revealing the layer underneath.

The net result: **normal use → visible UI; screenshot / screen-recording → watermark**.

---

## Project Structure

```
HiddenLogoShowOnScreenshotDemo/
├── HiddenLogoShowOnScreenshotDemoApp.swift   # App entry point
└── ContentView.swift                         # All demo code
    ├── ScreenshotSwappingView                # ← Public-facing SwiftUI API
    ├── SecureHostedView                      # UIViewRepresentable bridge
    ├── SecureHostingContainerView            # Core UIKit implementation
    └── Demo cards (HeaderCard, GrokCard, MarketCard, …)
```

---

## Requirements

| | |
|---|---|
| **Platform** | iOS 16+ |
| **Language** | Swift 5 |
| **Frameworks** | SwiftUI, UIKit |
| **Xcode** | 16+ |

> The project's deployment target is set in `project.pbxproj`. The underlying technique relies on `UITextField.isSecureTextEntry` behaviour that has been consistent since iOS 16.

---

## Running the Demo

1. Clone the repository.
2. Open `HiddenLogoShowOnScreenshotDemo.xcodeproj` in Xcode.
3. Select a simulator or a physical device running iOS 16 or later.
4. Build and run (`⌘ R`).
5. Take a screenshot (`⌘ S` in the simulator, or the hardware button combination on a device).
6. Open the Photos app — the watermark is visible in the saved image while the live screen still shows the original UI.

---

## Integrating Into Your Own App

Only two things are needed from `ContentView.swift`:

### 1 — Copy `SecureHostedView` and `SecureHostingContainerView`

These are the UIKit plumbing. Drop them anywhere in your project (they have no dependencies outside SwiftUI and UIKit).

### 2 — Use `ScreenshotSwappingView`

```swift
ScreenshotSwappingView {
    // Shown ONLY in screenshots / screen recordings
    MyWatermarkView()
} visibleContent: {
    // Shown on-screen during normal use
    MyNormalButton()
}
.frame(width: 120, height: 44)
```

`ScreenshotSwappingView` is a generic SwiftUI `View` that wraps the two layers:

```swift
struct ScreenshotSwappingView<CapturedContent: View, VisibleContent: View>: View {
    @ViewBuilder var capturedContent: CapturedContent   // watermark layer
    @ViewBuilder var visibleContent: VisibleContent     // on-screen layer

    var body: some View {
        ZStack {
            capturedContent          // rendered below, revealed on capture
            SecureHostedView {
                visibleContent       // rendered above, hidden on capture
            }
        }
    }
}
```

#### Sizing

Always give `ScreenshotSwappingView` an explicit frame. The secure canvas is pinned to the bounds of `SecureHostingContainerView`, so the frame drives the geometry of both layers.

#### Interactivity

The visible content hosted inside the secure canvas has `isUserInteractionEnabled = false` — touch events fall through to the `ZStack`'s background. If you need the on-screen control to be tappable, place a transparent tap target outside `ScreenshotSwappingView` and overlay it at the call site.

---

## Caveats

### Relies on a private UIKit subview hierarchy

`SecureHostingContainerView` locates the secure canvas by walking the private subview tree of `UITextField` and matching against the class-name fragment `"Canvas"` or `"ContentView"`. Apple could rename or restructure this private hierarchy in a future iOS release.

A **graceful fallback** is already included: if the canvas cannot be found, the visible content is still shown correctly (attached directly to the text field as a subview), so the app never breaks — only the capture-hiding feature would stop working until the lookup is updated.

### App Review

This technique does not use any private APIs directly — it only reads the subview list of a standard `UITextField`. The approach has been shipped in production by major iOS applications. That said, it operates in a grey area of UIKit internals, and future OS changes may affect its behaviour. Evaluate accordingly before shipping.

### Simulator vs. Device

Screenshot capture behaviour is consistent between the iOS Simulator and physical devices. Screen-recording blanking behaves identically for the secure canvas on both.

---

## License

MIT. See [LICENSE](LICENSE) for details.
