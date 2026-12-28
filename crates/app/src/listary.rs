// Copyright (C) 2026 Koimsurai
// SPDX-License-Identifier: AGPL-3.0-only
// Additional terms under section 7 of the license: see NOTICE.

//! Listary's popup menu, opened with its own hotkey. Arke's double-click-on-empty action uses it.

use crate::platform::hotkey::{Chord, press};

/// Listary's Options › Hotkey › "Show popup menu".
const LISTARY_MENU_HOTKEY: &str = "ctrl-alt-m";

/// Sends Listary's "Show popup menu" hotkey, so Listary opens its menu at the pointer.
pub(crate) fn show_menu() {
    let Some(chord) = Chord::parse(LISTARY_MENU_HOTKEY) else {
        log::warn!("Listary menu hotkey {LISTARY_MENU_HOTKEY} is not a key chord");
        return;
    };
    if !press(&chord) {
        log::warn!("could not send Listary menu hotkey {LISTARY_MENU_HOTKEY}");
    }
}
