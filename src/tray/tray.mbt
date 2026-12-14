// Copyright 2026 Leo Cheng
// SPDX-License-Identifier: Apache-2.0

///|
/// Kind of a system-tray menu entry.
#derive(Eq, Debug)
pub(all) enum MenuItemKind {
  Action
  Check(Bool)
  Separator
  Submenu(Array[MenuItem])
}

///|
/// Single menu entry inside a system-tray menu.
#derive(Eq, Debug)
pub(all) struct MenuItem {
  id : String
  label : String
  enabled : Bool
  kind : MenuItemKind
}

///|
/// Construct an actionable menu item.
pub fn MenuItem::action(
  id : String,
  label : String,
  enabled~ : Bool = true,
) -> MenuItem {
  { id, label, enabled, kind: Action, }
}

///|
/// Construct a checkable menu item.
pub fn MenuItem::check(
  id : String,
  label : String,
  checked~ : Bool = false,
  enabled~ : Bool = true,
) -> MenuItem {
  { id, label, enabled, kind: Check(checked), }
}

///|
/// Construct a menu separator.
pub fn MenuItem::separator() -> MenuItem {
  { id: "", label: "", enabled: false, kind: Separator, }
}

///|
/// Construct a submenu entry containing child items.
pub fn MenuItem::submenu(
  id : String,
  label : String,
  items : Array[MenuItem],
  enabled~ : Bool = true,
) -> MenuItem {
  { id, label, enabled, kind: Submenu(items), }
}

///|
/// Events emitted by a system tray icon and its menu.
#derive(Eq, Debug)
pub(all) enum TrayEvent {
  Activated
  ContextMenu
  MenuClicked(String)
}

///|
/// Declarative tray icon state.
#derive(Eq, Debug)
pub(all) struct TraySpec {
  tooltip : String
  title : String
  visible : Bool
  menu : Array[MenuItem]
}

///|
/// Construct a `TraySpec` with optional initial fields.
pub fn TraySpec::new(
  tooltip~ : String = "",
  title~ : String = "",
  visible~ : Bool = true,
  menu~ : Array[MenuItem] = [],
) -> TraySpec {
  { tooltip, title, visible, menu, }
}

///|
/// Open system-tray provider contract for desktop shells and headless test doubles.
pub(open) trait TrayHost {
  fn set_tooltip(Self, String) -> Unit raise @moonapp.AppError
  fn set_title(Self, String) -> Unit raise @moonapp.AppError
  fn set_menu(Self, Array[MenuItem]) -> Unit raise @moonapp.AppError
  fn set_visible(Self, Bool) -> Unit raise @moonapp.AppError
  fn poll_event(Self) -> TrayEvent?
}

///|
/// Deterministic in-memory `TrayHost` for headless and cross-target testing.
pub struct MemoryTray {
  mut state : TraySpec
  events : Array[TrayEvent]
}

///|
/// Create a `MemoryTray` from an optional initial `TraySpec`.
pub fn MemoryTray::new(spec~ : TraySpec = TraySpec::new()) -> MemoryTray {
  { state: spec, events: [], }
}

///|
/// Return a snapshot of the current `TraySpec`.
pub fn MemoryTray::spec(self : MemoryTray) -> TraySpec {
  self.state
}

///|
fn find_in_menu(items : Array[MenuItem], id : String) -> MenuItem? {
  for item in items {
    if item.id == id && item.kind != Separator {
      return Some(item)
    }
    match item.kind {
      Submenu(children) =>
        match find_in_menu(children, id) {
          Some(found) => return Some(found)
          None => ()
        }
      _ => ()
    }
  }
  None
}

///|
/// Find a menu item recursively by `id`.
pub fn MemoryTray::find_item(self : MemoryTray, id : String) -> MenuItem? {
  find_in_menu(self.state.menu, id)
}

///|
fn trigger_in_menu(items : Array[MenuItem], id : String) -> Bool {
  for i in 0..<items.length() {
    let item = items[i]
    if item.id == id {
      if !item.enabled {
        return false
      }
      match item.kind {
        Action => return true
        Check(checked) => {
          items[i] = { ..item, kind: Check(!checked), }
          return true
        }
        Separator | Submenu(_) => return false
      }
    }
    match item.kind {
      Submenu(children) => if trigger_in_menu(children, id) { return true }
      _ => ()
    }
  }
  false
}

///|
/// Simulate clicking a menu item by `id`, toggling check state and queuing `MenuClicked(id)`.
pub fn MemoryTray::trigger_menu(self : MemoryTray, id : String) -> Bool {
  if id.is_empty() {
    return false
  }
  if trigger_in_menu(self.state.menu, id) {
    self.events.push(MenuClicked(id))
    true
  } else {
    false
  }
}

///|
/// Simulate primary activation of the tray icon.
pub fn MemoryTray::trigger_activate(self : MemoryTray) -> Unit {
  self.events.push(Activated)
}

///|
/// Simulate opening the tray context menu.
pub fn MemoryTray::trigger_context_menu(self : MemoryTray) -> Unit {
  self.events.push(ContextMenu)
}

///|
pub impl TrayHost for MemoryTray with fn set_tooltip(self, tooltip) {
  self.state = { ..self.state, tooltip, }
}

///|
pub impl TrayHost for MemoryTray with fn set_title(self, title) {
  self.state = { ..self.state, title, }
}

///|
pub impl TrayHost for MemoryTray with fn set_menu(self, menu) {
  self.state = { ..self.state, menu, }
}

///|
pub impl TrayHost for MemoryTray with fn set_visible(self, visible) {
  self.state = { ..self.state, visible, }
}

///|
pub impl TrayHost for MemoryTray with fn poll_event(self) {
  if self.events.is_empty() {
    None
  } else {
    Some(self.events.remove(0))
  }
}
