// Copyright 2026 Leo Cheng
// SPDX-License-Identifier: Apache-2.0

///|
test "MemoryHotkey registers, rejects conflicts, triggers, and unregisters" {
  let host = @tray.MemoryHotkey::new()
  let mods = @moonapp.Modifiers::from_bits(2)
  let hk1 = @tray.Hotkey::new("capture", @moonapp.Key::K, modifiers=mods)
  try! @tray.HotkeyHost::register(host, hk1)
  assert_true(@tray.HotkeyHost::is_registered(host, "capture"))
  assert_eq(host.registered().length(), 1)

  let dup_id = @tray.Hotkey::new("capture", @moonapp.Key::J, modifiers=mods)
  let r1 = Ok(@tray.HotkeyHost::register(host, dup_id)) catch { e => Err(e) }
  assert_true(r1 is Err(@moonapp.AppError::Refused(_)))

  let dup_chord = @tray.Hotkey::new("other", @moonapp.Key::K, modifiers=mods)
  let r2 = Ok(@tray.HotkeyHost::register(host, dup_chord)) catch { e => Err(e) }
  assert_true(r2 is Err(@moonapp.AppError::Refused(_)))

  assert_true(host.trigger("capture"))
  assert_true(host.trigger("capture", pressed=false))
  assert_true(!host.trigger("missing"))
  assert_eq(@tray.HotkeyHost::poll_event(host), Some(@tray.Pressed("capture")))
  assert_eq(@tray.HotkeyHost::poll_event(host), Some(@tray.Released("capture")))
  assert_eq(@tray.HotkeyHost::poll_event(host), None)

  try! @tray.HotkeyHost::unregister(host, "capture")
  assert_true(!@tray.HotkeyHost::is_registered(host, "capture"))
}
