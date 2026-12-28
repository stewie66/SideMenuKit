# SideMenuKit

A menu that stays hidden until you swipe in from the side, so an app can use the whole iPhone Duo screen. Works on the outer and inner displays.

Needs Xcode 27.1 or later to build. Runs on iOS 18 and up.

## Try the demo

1. Open `Demo/SideMenuDemo.xcodeproj` in Xcode.
2. Choose the iPhone Duo simulator and run.
3. Turn on **Outline camera and fold** to see what the system reports as blocked.

## Use it in an app

Add this folder as a local package (File > Add Package Dependencies > Add Local), then:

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

## Options

Set these on a `SideMenuConfiguration` and pass it as `configuration:`.

| Option | Default | What it does |
|---|---|---|
| `autoHideAfter` | 4 | Seconds before the menu hides. `nil` keeps it open. |
| `whenBarsAreHorizontal` | `.sideMenu(.trailing)` | For the inner display in portrait and other iPhones. `.systemToolbar` shows the same actions in a bottom bar. |
| `showsTitles` | true | Labels under icons |
| `showsHandle` | true | Thin tab at the edge, which can also be tapped |
| `hidesStatusBar` | true | Hides the clock and battery |
| `extraTopClearance` | 0 | Extra space at the top of the strip |
| `itemWidth`, `itemHeight` | 64, 54 | Button size in points |

## What to check in the simulator

- [ ] Outer display: the menu opens below the camera, and the grid reaches the right edge
- [ ] Tapping cells near the right edge still works
- [ ] Opening and closing the phone keeps the text and the menu state
- [ ] Inner display, portrait: the menu or the bottom bar appears, depending on the setting
- [ ] Split View, app on the left: the menu is on the left, and the swipe works there
- [ ] Partly folded like a laptop: the menu sits on one side of the fold
- [ ] Page demo: More steps through the remaining actions
