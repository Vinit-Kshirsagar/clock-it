# Desktop widget

Clock It ships a native macOS widget. It is the system desktop widget, not a floating window.

## Add it

1. Run Clock It once so macOS can register the widget extension.
2. Control-click the wallpaper and choose **Edit Widgets**.
3. Search for **Clock It**.
4. Add the small, medium, or large widget to the desktop.

You can also add it from Notification Center.

## Update the design

1. Choose a style in the studio.
2. Click **Update Desktop Widget**.
3. The widget reloads with the new style.

The studio preview ticks every second. The desktop widget updates on the minute, which is the WidgetKit timeline Clock It uses.

## Color

macOS can render desktop widgets in a muted style. For full color:

**System Settings → Desktop & Dock → Widgets → Widget style → Full Color**

## Requirements

- The app and widget must be signed with the same development team.
- Both targets must include the app group `group.com.vinitk.clockit`.
- The widget extension lives at `ClockIt.app/Contents/PlugIns/ClockItWidget.appex`.
