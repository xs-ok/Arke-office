// Copyright (C) 2026 Koimsurai
// SPDX-License-Identifier: AGPL-3.0-only
// Additional terms under section 7 of the license: see NOTICE.

//! A key that works in every program (#293): `RegisterHotKey` on a thread of its own.
//!
//! The thread owns the registration (a hotkey belongs to the thread that made it) and sleeps in
//! `GetMessageW` until Windows posts `WM_HOTKEY`, so while nothing is pressed it costs no CPU and
//! no hook runs in other programs. Each press is sent on the channel for the UI thread; dropping
//! the [`Registration`] unregisters the key and ends the thread.

use std::thread::JoinHandle;

use windows::Win32::Foundation::{ERROR_HOTKEY_ALREADY_REGISTERED, LPARAM, WPARAM};
use windows::Win32::System::Threading::GetCurrentThreadId;
use windows::Win32::UI::Input::KeyboardAndMouse::{
    HOT_KEY_MODIFIERS, INPUT, INPUT_0, INPUT_KEYBOARD, KEYBD_EVENT_FLAGS, KEYBDINPUT,
    KEYEVENTF_KEYUP, MOD_ALT, MOD_CONTROL, MOD_NOREPEAT, MOD_SHIFT, MOD_WIN, RegisterHotKey,
    SendInput, UnregisterHotKey, VIRTUAL_KEY,
};
use windows::Win32::UI::WindowsAndMessaging::{
    GetMessageW, MSG, PM_NOREMOVE, PeekMessageW, PostThreadMessageW, WM_HOTKEY, WM_QUIT,
};

use crate::hotkey::{Chord, HotkeyError, virtual_key};

/// Id of the one hotkey this thread registers.
const ID: i32 = 1;

/// A registered global key. Dropping it gives the key back.
pub struct Registration {
    thread_id: u32,
    thread: Option<JoinHandle<()>>,
}

/// Registers `chord`; each press sends `()` on `tx` (a full channel drops the press).
///
/// # Errors
/// [`HotkeyError::Taken`] when another program has the key, [`HotkeyError::Unsupported`] for a
/// key without a virtual-key code.
pub fn register(chord: &Chord, tx: flume::Sender<()>) -> Result<Registration, HotkeyError> {
    let vk = virtual_key(&chord.key).ok_or(HotkeyError::Unsupported)?;
    let mut modifiers = MOD_NOREPEAT;
    for (on, flag) in [
        (chord.ctrl, MOD_CONTROL),
        (chord.alt, MOD_ALT),
        (chord.shift, MOD_SHIFT),
        (chord.win, MOD_WIN),
    ] {
        if on {
            modifiers = HOT_KEY_MODIFIERS(modifiers.0 | flag.0);
        }
    }
    let (ready_tx, ready_rx) = flume::bounded::<Result<u32, HotkeyError>>(1);
    let thread = std::thread::Builder::new()
        .name("global-hotkey".into())
        .spawn(move || run(modifiers, vk, &tx, &ready_tx))
        .map_err(|err| HotkeyError::Failed(err.to_string()))?;
    match ready_rx.recv() {
        Ok(Ok(thread_id)) => Ok(Registration {
            thread_id,
            thread: Some(thread),
        }),
        Ok(Err(err)) => {
            let _ = thread.join();
            Err(err)
        }
        Err(_) => Err(HotkeyError::Failed("the hotkey thread ended".into())),
    }
}

/// Presses `chord` once, as the user would on the keyboard. Whether Windows took every event.
pub fn press(chord: &Chord) -> bool {
    const VK_LSHIFT: u16 = 0xA0;
    const VK_LCONTROL: u16 = 0xA2;
    const VK_LMENU: u16 = 0xA4;
    const VK_LWIN: u16 = 0x5B;

    let Some(key) = virtual_key(&chord.key).and_then(|vk| u16::try_from(vk).ok()) else {
        return false;
    };
    let mut keys = Vec::with_capacity(5);
    for (held, vk) in [
        (chord.ctrl, VK_LCONTROL),
        (chord.alt, VK_LMENU),
        (chord.shift, VK_LSHIFT),
        (chord.win, VK_LWIN),
    ] {
        if held {
            keys.push(vk);
        }
    }
    keys.push(key);

    let event = |vk: u16, up: bool| INPUT {
        r#type: INPUT_KEYBOARD,
        Anonymous: INPUT_0 {
            ki: KEYBDINPUT {
                wVk: VIRTUAL_KEY(vk),
                dwFlags: if up {
                    KEYEVENTF_KEYUP
                } else {
                    KEYBD_EVENT_FLAGS::default()
                },
                ..Default::default()
            },
        },
    };
    let mut inputs = Vec::with_capacity(keys.len() * 2);
    for &vk in &keys {
        inputs.push(event(vk, false));
    }
    for &vk in keys.iter().rev() {
        inputs.push(event(vk, true));
    }
    #[expect(
        clippy::cast_possible_wrap,
        reason = "size_of::<INPUT>() is a few dozen bytes"
    )]
    let size = std::mem::size_of::<INPUT>() as i32;
    // SAFETY: inputs is fully initialised with keyboard events.
    let sent = unsafe { SendInput(&inputs, size) };
    sent == u32::try_from(inputs.len()).unwrap_or(u32::MAX)
}

fn run(
    modifiers: HOT_KEY_MODIFIERS,
    vk: u32,
    tx: &flume::Sender<()>,
    ready: &flume::Sender<Result<u32, HotkeyError>>,
) {
    let mut msg = MSG::default();
    // Makes this thread's message queue, so a quit posted right after `ready` isn't lost.
    // SAFETY: msg is a valid out pointer; PM_NOREMOVE leaves the queue as it is.
    let _ = unsafe { PeekMessageW(&raw mut msg, None, 0, 0, PM_NOREMOVE) };
    // SAFETY: no window: the key is posted to this thread's queue, which this thread reads.
    if let Err(err) = unsafe { RegisterHotKey(None, ID, modifiers, vk) } {
        let taken = err.code() == ERROR_HOTKEY_ALREADY_REGISTERED.to_hresult();
        let _ = ready.send(Err(if taken {
            HotkeyError::Taken
        } else {
            HotkeyError::Failed(err.to_string())
        }));
        return;
    }
    // SAFETY: no arguments.
    let _ = ready.send(Ok(unsafe { GetCurrentThreadId() }));
    // GetMessageW is positive for every message but WM_QUIT (0) and an error (-1).
    // SAFETY: msg is a valid out pointer for this thread's own queue.
    while unsafe { GetMessageW(&raw mut msg, None, 0, 0) }.0 > 0 {
        if msg.message == WM_HOTKEY {
            let _ = tx.try_send(());
        }
    }
    // SAFETY: the key this thread registered above.
    if let Err(err) = unsafe { UnregisterHotKey(None, ID) } {
        log::debug!("global hotkey: could not unregister: {err}");
    }
}

impl Drop for Registration {
    fn drop(&mut self) {
        // SAFETY: plain call; a thread that already ended just makes it fail.
        let posted = unsafe { PostThreadMessageW(self.thread_id, WM_QUIT, WPARAM(0), LPARAM(0)) };
        if let Err(err) = posted {
            // The thread stays until the process ends; the key stays registered with it.
            log::warn!("global hotkey: could not stop its thread: {err}");
            return;
        }
        if let Some(thread) = self.thread.take() {
            let _ = thread.join();
        }
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    /// The real system on a key nobody has: registers, and gives the key back so it can be
    /// registered again. No key is pressed. It does touch the desktop's hotkey table for a
    /// moment, so it runs on request: `cargo test -p arke-platform live_ -- --ignored`.
    #[test]
    #[ignore = "registers a global key on the real desktop"]
    fn live_registration_is_given_back_on_drop() {
        let chord = Chord::parse("ctrl-alt-shift-f23").unwrap();
        let (tx, _rx) = flume::bounded(1);
        let first = register(&chord, tx.clone()).unwrap();
        assert_eq!(register(&chord, tx.clone()).err(), Some(HotkeyError::Taken));
        drop(first);
        drop(register(&chord, tx).unwrap());
    }
}
