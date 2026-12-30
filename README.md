# SideMenuKit

A menu that stays hidden until you swipe in from the side, so an app can use the whole iPhone Duo screen. Works on the outer and inner displays.

Needs Xcode 27.1 or later to build. Runs on iOS 18 and up.

It also builds for macOS 15 and up, where the menu does nothing. Code shared with a Mac app can use it without `#if os(iOS)`, and the Mac keeps its own toolbar.

## Try the demo

1. Open `Demo/SideMenuDemo.xcodeproj` in Xcode.
2. Choose the iPhone Duo simulator and run.
3. Turn on **Outline camera and fold** to see what the system reports as blocked.

## Use it in an app

Add the package, from version 1.0.1:

```swift
.package(url: "https://github.com/stewie66/SideMenuKit", from: "1.0.1")
```

Then:

```swift
import SideMenuKit

struct EditorView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var menuOpen = false

    var body: some View {
        Editor()
            .sideMenu(isPresented: $menuOpen) {
                SideMenuItem("Back", systemImage: "chevron.backward") { dismiss() }
                SideMenuItem("Bold", systemImage: "bold") { toggleBold() }
                    .selected(isBold)
                    .keyboardShortcut("b")
                SideMenuItem("Delete", systemImage: "trash") { delete() }
                    .destructive()
            }
    }
}
```

- Apply it **inside** the NavigationStack, on the screen's content.
- **Include a Back item** on pushed screens. The navigation bar is hidden, so its back button is gone and swipe-back may be too.
- To use the menu only on iPhone Duo, add `.detectsFoldablePhone()` to the app's root view, read `@Environment(\.isFoldablePhone)` in the screen, and pass it as `isEnabled:`. Show the screen's own toolbar when it's false.
- Pass `isEnabled: false` to show the screen's own bars instead, for example from a setting.
- Your content decides how much of the width it uses. Add `.ignoresSafeArea(.container, edges: .horizontal)` to grids and canvases, and leave text inside the safe area.

## Items that open a menu

An item can open a native menu, with submenus, pickers and toggles. The side menu stays out while it's open:

```swift
SideMenuItem("Format", systemImage: "paintbrush", menu: {
    Toggle("Bold", isOn: $isBold)
    Picker("Alignment", selection: $alignment) { … }
})
```

Write out `menu:`. Without it, Swift takes a closure of several views for a button's action, and the button does nothing.

For a title too long to fit under its icon, add `.shortTitle("Extend")`. VoiceOver still reads the title.

## Filling the screen

With the bars hidden, your own bars and panels have to keep clear of the camera and the fold.

- **Bars:** add `.fillsScreenWidth()` to run a bar's background to both sides, and pad its content by `@Environment(\.barInsets)` to keep it clear of the camera.
- **Anything else near the camera:** `CameraClearance` says where the camera covers a view. Read it with `onGeometryChange(for: CameraClearance.self) { CameraClearance($0) }`.
- **Partly folded:** `FoldPosition` gives the space on each side of a fold that runs from top to bottom. Read it the same way.
- **Top of the screen:** iOS keeps touches in the top 20 points of iPhone Duo's screen. Start anything people tap below `FullScreen.untouchableTop`. The menu does this itself.

## Options

Set these on a `SideMenuConfiguration` and pass it as `configuration:`.

| Option | Default | What it does |
|---|---|---|
| `autoHideAfter` | 4 | Seconds before the menu hides. `nil` keeps it open. |
| `peeksWhenOpened` | true | Shows the menu for a moment when the screen opens and when the app comes back from the background. Taps elsewhere still reach the content. |
| `whenBarsAreHorizontal` | `.sideMenu(.trailing)` | For the inner display in portrait and other iPhones. `.systemToolbar` shows the same actions in a bottom bar. |
| `showsTitles` | true | Labels under icons |
| `showsHandle` | true | Thin tab at the edge, which can also be tapped |
| `hidesStatusBar` | true | Hides the clock and battery |
| `extraTopClearance` | 0 | Extra space at the top of the strip |
| `itemWidth`, `itemHeight` | 64, 54 | Button size in points |
| `nextPageTitle`, `nextPageSystemImage` | More, `ellipsis` | The button that shows the next page of items |

## What to check in the simulator

- [ ] Outer display: the menu opens below the camera, and the grid reaches the right edge
- [ ] Tapping cells near the right edge still works
- [ ] Opening and closing the phone keeps the text and the menu state
- [ ] Inner display, portrait: the menu or the bottom bar appears, depending on the setting
- [ ] Split View, app on the left: the menu is on the left, and the swipe works there
- [ ] Partly folded like a laptop: the menu sits on one side of the fold
- [ ] Page demo: Next steps through the remaining actions, and Style opens a menu that holds the panel open
- [ ] Page demo: with the keyboard open, the menu shows as many buttons as fit above it
- [ ] Page demo: the bar at the bottom reaches both sides, with its text clear of the camera

## License

SideMenuKit is available under the MIT License. See [LICENSE](LICENSE).
