// Copyright (C) 2026 Koimsurai
// SPDX-License-Identifier: AGPL-3.0-only
// Additional terms under section 7 of the license: see NOTICE.

//! GPUI tests for the Listary popup-menu hotkey field in Settings: shown with the Listary
//! empty-space double-click, recording a new key, showing the current key, and hiding again.

use super::kit::change;
use super::*;
use crate::settings::DoubleClickEmpty;

fn settings_with<'a>(
    cx: &'a mut TestAppContext,
    double_click_empty: DoubleClickEmpty,
    listary_hotkey: &'static str,
) -> (Entity<Workspace>, &'a mut VisualTestContext) {
    let fs = FakeFs::new();
    fs.insert_dir(r"C:\l", vec![file("a.txt", 1)]);
    let (ws, cx) = setup_workspace(cx, fs, r"C:\l");
    let view = ws.update(cx, |ws, _| ws.active_view().clone());
    wait_until(cx, &view, "load", loaded(r"C:\l"));
    cx.simulate_resize(gpui::size(gpui::px(1400.), gpui::px(2400.)));
    change(cx, |s| {
        s.double_click_empty = double_click_empty;
        s.listary_hotkey = listary_hotkey.to_owned();
    });
    cx.dispatch_action(crate::workspace::OpenSettings);
    cx.run_until_parked();
    settings_category(cx, &t!("settings.page_browsing"));
    (ws, cx)
}

/// The Listary hotkey field's accessible name after its row's title, or `None` when it isn't
/// drawn.
fn field_label(cx: &mut VisualTestContext) -> Option<String> {
    screen::connect(cx);
    let prefix = format!("{}, ", t!("settings.listary_hotkey"));
    screen::Screen::read(cx)
        .with_role("Button")
        .find_map(|n| n.label().strip_prefix(&prefix).map(str::to_owned))
}

/// What a screen reader calls the field while it shows `value`.
fn field_name(value: &str) -> String {
    format!("{}, {value}", t!("settings.listary_hotkey"))
}

#[gpui::test]
fn the_listary_hotkey_is_shown_recorded_and_hidden(cx: &mut TestAppContext) {
    let (_ws, cx) = settings_with(cx, DoubleClickEmpty::Listary, "ctrl-alt-m");
    assert_eq!(
        field_label(cx).as_deref(),
        Some("Ctrl+Alt+M"),
        "choosing Listary shows its hotkey field"
    );

    // A screen reader presses the field, as a pointer does.
    press_as(cx, "Button", &field_name("Ctrl+Alt+M"));
    let waiting = t!("shortcuts.press").into_owned();
    assert_eq!(field_label(cx).as_deref(), Some(waiting.as_str()));

    // A key that Listary can't be sent is ignored, and recording goes on.
    cx.simulate_keystrokes("u");
    cx.run_until_parked();
    assert_eq!(settings(cx).listary_hotkey, "ctrl-alt-m");
    assert_eq!(field_label(cx).as_deref(), Some(waiting.as_str()));

    // Esc gives up without changing the hotkey.
    cx.simulate_keystrokes("escape");
    cx.run_until_parked();
    assert_eq!(settings(cx).listary_hotkey, "ctrl-alt-m");
    assert_eq!(field_label(cx).as_deref(), Some("Ctrl+Alt+M"));

    // Enter starts again from the keyboard, and the next chord is stored and shown.
    cx.simulate_keystrokes("enter");
    cx.run_until_parked();
    assert_eq!(field_label(cx).as_deref(), Some(waiting.as_str()));
    cx.simulate_keystrokes("ctrl-alt-n");
    cx.run_until_parked();
    assert_eq!(settings(cx).listary_hotkey, "ctrl-alt-n");
    assert_eq!(field_label(cx).as_deref(), Some("Ctrl+Alt+N"));

    // Neither other double-click action shows the field.
    for action in [DoubleClickEmpty::Up, DoubleClickEmpty::None] {
        change(cx, |s| s.double_click_empty = action);
        assert_eq!(
            field_label(cx),
            None,
            "{action:?} hides the Listary hotkey field"
        );
    }

    // Choosing Listary again brings it back with the hotkey already recorded.
    change(cx, |s| s.double_click_empty = DoubleClickEmpty::Listary);
    assert_eq!(field_label(cx).as_deref(), Some("Ctrl+Alt+N"));
}
