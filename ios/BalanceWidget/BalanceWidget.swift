import SwiftUI
import WidgetKit

// Home screen widget: total balance and this month's spending, already
// formatted by the app in the user's language (home_widget_updater.dart),
// like the Android one (BalanceWidgetProvider.kt). Tapping it opens the
// app; "+" opens "Add transaction". A small widget has a single tap area,
// so only the medium one shows "+".

/// Shared with the app (Runner.entitlements), where home_widget writes.
private let appGroup = "group.app.matumizi"

/// The same links as on Android. `homeWidget` lets home_widget hand them to
/// Dart (HomeWidget.widgetClicked); isWidgetAddLink() reads "add".
private let openLink = URL(string: "expensetracker://open?homeWidget")!
private let addLink = URL(string: "expensetracker://add?homeWidget")!

struct BalanceEntry: TimelineEntry {
  let date: Date
  let label: String
  let balance: String
  let month: String
  let add: String

  /// What the app last sent, or the default texts before its first update.
  static func stored() -> BalanceEntry {
    let data = UserDefaults(suiteName: appGroup)
    return BalanceEntry(
      date: Date(),
      label: data?.string(forKey: "label") ?? NSLocalizedString("widget_label", comment: ""),
      balance: data?.string(forKey: "balance") ?? "—",
      month: data?.string(forKey: "month") ?? NSLocalizedString("widget_open_app", comment: ""),
      add: data?.string(forKey: "add") ?? NSLocalizedString("widget_add", comment: "")
    )
  }

  /// Made-up amount for the widget gallery, before any data.
  static let sample = BalanceEntry(
    date: Date(),
    label: NSLocalizedString("widget_label", comment: ""),
    balance: "1 250,00",
    month: NSLocalizedString("widget_open_app", comment: ""),
    add: NSLocalizedString("widget_add", comment: "")
  )
}

/// One entry, replaced only when the app asks (HomeWidget.updateWidget):
/// the content changes with the user's data, never with time.
struct BalanceProvider: TimelineProvider {
  func placeholder(in context: Context) -> BalanceEntry { .sample }

  func getSnapshot(in context: Context, completion: @escaping (BalanceEntry) -> Void) {
    let entry = BalanceEntry.stored()
    completion(context.isPreview && entry.balance == "—" ? .sample : entry)
  }

  func getTimeline(in context: Context, completion: @escaping (Timeline<BalanceEntry>) -> Void) {
    completion(Timeline(entries: [.stored()], policy: .never))
  }
}

struct BalanceWidgetView: View {
  @Environment(\.widgetFamily) private var family
  let entry: BalanceEntry

  var body: some View {
    VStack(alignment: .leading, spacing: 4) {
      HStack(alignment: .center) {
        Text(entry.label)
          .font(.subheadline)
          .foregroundColor(.white.opacity(0.8))
          .lineLimit(1)
        Spacer(minLength: 8)
        if family != .systemSmall {
          Link(destination: addLink) {
            Image(systemName: "plus")
              .font(.title3.weight(.semibold))
              .foregroundColor(.white)
              .frame(width: 40, height: 40)
              .background(Circle().fill(Color.white.opacity(0.2)))
          }
          .accessibilityLabel(entry.add)
        }
      }
      Spacer(minLength: 0)
      Text(entry.balance)
        .font(.system(size: 30, weight: .bold))
        .foregroundColor(.white)
        .lineLimit(1)
        .minimumScaleFactor(0.45)
      Spacer(minLength: 0)
      Text(entry.month)
        .font(.footnote)
        .foregroundColor(.white.opacity(0.9))
        .lineLimit(2)
    }
    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
    .widgetURL(openLink)
    .widgetBackground(cardGradient)
  }

  /// The app's purple-to-orange balance card (widget_background.xml).
  private var cardGradient: LinearGradient {
    LinearGradient(
      colors: [
        Color(red: 0x8B / 255, green: 0x3D / 255, blue: 0xFF / 255),
        Color(red: 0xFF / 255, green: 0x7A / 255, blue: 0x45 / 255),
      ],
      startPoint: .topLeading,
      endPoint: .bottomTrailing
    )
  }
}

extension View {
  /// iOS 17 draws the background itself (and its margins); before, the
  /// widget pads and paints it.
  @ViewBuilder
  fileprivate func widgetBackground(_ background: LinearGradient) -> some View {
    if #available(iOS 17.0, *) {
      containerBackground(for: .widget) { background }
    } else {
      padding().background(background)
    }
  }
}

@main
struct BalanceWidget: Widget {
  /// Named by the app in HomeWidget.updateWidget(iOSName:).
  let kind = "BalanceWidget"

  var body: some WidgetConfiguration {
    StaticConfiguration(kind: kind, provider: BalanceProvider()) { entry in
      BalanceWidgetView(entry: entry)
    }
    .configurationDisplayName(Text("widget_name"))
    .description(Text("widget_description"))
    .supportedFamilies([.systemSmall, .systemMedium])
  }
}
