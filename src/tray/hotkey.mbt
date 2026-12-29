// Copyright 2026 Leo Cheng
// SPDX-License-Identifier: Apache-2.0

///|
/// Global system-wide shortcut binding.
#derive(Eq, Debug)
pub(all) struct Hotkey {
  id : String
  key : @moonapp.Key
  modifiers : @moonapp.Modifiers
}

///|
/// Construct a `Hotkey` binding.
pub fn Hotkey::new(
  id : String,
  key : @moonapp.Key,
  modifiers~ : @moonapp.Modifiers = @moonapp.Modifiers::from_bits(0),
) -> Hotkey {
  { id, key, modifiers, }
}

///|
/// Event emitted when a registered global hotkey fires.
#derive(Eq, Debug)
pub(all) enum HotkeyEvent {
  Pressed(String)
  Released(String)
}

///|
/// Open global-hotkey host contract for desktop shells and headless test doubles.
pub(open) trait HotkeyHost {
  fn register(Self, Hotkey) -> Unit raise @moonapp.AppError
  fn unregister(Self, String) -> Unit raise @moonapp.AppError
  fn is_registered(Self, String) -> Bool
  fn poll_event(Self) -> HotkeyEvent?
}

///|
/// Deterministic in-memory `HotkeyHost` enforcing unique IDs and key chords.
pub struct MemoryHotkey {
  bindings : Array[Hotkey]
  events : Array[HotkeyEvent]
}

///|
/// Create an empty `MemoryHotkey` registry.
pub fn MemoryHotkey::new() -> MemoryHotkey {
  { bindings: [], events: [], }
}

///|
/// Simulate pressing or releasing a registered hotkey by `id`.
pub fn MemoryHotkey::trigger(
  self : MemoryHotkey,
  id : String,
  pressed~ : Bool = true,
) -> Bool {
  if !HotkeyHost::is_registered(self, id) {
    return false
  }
  self.events.push(if pressed { Pressed(id) } else { Released(id) })
  true
}

///|
/// Return a snapshot of all currently registered bindings.
pub fn MemoryHotkey::registered(self : MemoryHotkey) -> Array[Hotkey] {
  self.bindings.copy()
}

///|
pub impl HotkeyHost for MemoryHotkey with fn register(self, hk) {
  if hk.id.is_empty() {
    raise @moonapp.AppError::Refused("hotkey id cannot be empty")
  }
  for existing in self.bindings {
    if existing.id == hk.id {
      raise @moonapp.AppError::Refused("duplicate hotkey id: \{hk.id}")
    }
    if existing.key == hk.key && existing.modifiers == hk.modifiers {
      raise @moonapp.AppError::Refused(
        "hotkey chord already registered by \{existing.id}",
      )
    }
  }
  self.bindings.push(hk)
}

///|
pub impl HotkeyHost for MemoryHotkey with fn unregister(self, id) {
  for i in 0..<self.bindings.length() {
    if self.bindings[i].id == id {
      ignore(self.bindings.remove(i))
      return
    }
  }
}

///|
pub impl HotkeyHost for MemoryHotkey with fn is_registered(self, id) {
  for existing in self.bindings {
    if existing.id == id {
      return true
    }
  }
  false
}

///|
pub impl HotkeyHost for MemoryHotkey with fn poll_event(self) {
  if self.events.is_empty() {
    None
  } else {
    Some(self.events.remove(0))
  }
}
