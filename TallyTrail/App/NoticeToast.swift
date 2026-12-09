import SwiftUI

/// Shows `AppModel.notice` as a short message at the bottom of the screen.
private struct NoticeToast: ViewModifier {
    @ObservedObject var app: AppModel

    func body(content: Content) -> some View {
        content.overlay(alignment: .bottom) {
            if let notice = app.notice {
                Label {
                    Text(notice.text)
                } icon: {
                    Image(systemName: "wifi.exclamationmark")
                }
                .font(.subheadline.weight(.semibold))
                .multilineTextAlignment(.leading)
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
                .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                .padding(.horizontal, 20)
                .padding(.bottom, 24)
                .transition(.move(edge: .bottom).combined(with: .opacity))
                .accessibilityElement(children: .combine)
                .accessibilityIdentifier("notice")
                .task(id: notice) {
                    UIAccessibility.post(notification: .announcement, argument: String(localized: notice.resource))
                    try? await Task.sleep(nanoseconds: 3_500_000_000)
                    if !Task.isCancelled {
                        app.notice = nil
                    }
                }
            }
        }
        .animation(.easeInOut(duration: 0.25), value: app.notice)
    }
}

extension AppModel.Notice {
    var text: LocalizedStringKey {
        switch self {
        case .noVideo: return "No video available right now. Try again later."
        }
    }

    var resource: String.LocalizationValue {
        switch self {
        case .noVideo: return "No video available right now. Try again later."
        }
    }
}

extension View {
    func noticeToast(app: AppModel) -> some View {
        modifier(NoticeToast(app: app))
    }
}
