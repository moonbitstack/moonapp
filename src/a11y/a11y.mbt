// Copyright 2026 Leo Cheng
// SPDX-License-Identifier: Apache-2.0

///|
/// An accessibility action initiated by an assistive technology (screen reader).
#derive(Eq, Debug)
pub(all) struct A11yRequest {
  node_id : String
  action : @spec.A11yAction
  value : String
}

///|
/// Construct an `A11yRequest`.
pub fn A11yRequest::new(
  node_id : String,
  action : @spec.A11yAction,
  value~ : String = "",
) -> A11yRequest {
  { node_id, action, value, }
}

///|
/// Open OS accessibility bridge contract (UIAutomation / NSAccessibility / AT-SPI2).
pub(open) trait A11yHost {
  fn apply_update(Self, @spec.A11yUpdate) -> Unit raise @moonapp.AppError
  fn set_focus(Self, String?) -> Unit raise @moonapp.AppError
  fn announce(Self, String) -> Unit raise @moonapp.AppError
  fn drain_actions(Self) -> Array[A11yRequest]
  fn current_tree(Self) -> @spec.A11yTree?
}

///|
/// Deterministic in-memory `A11yHost` for headless and cross-target testing.
pub struct MemoryA11y {
  mut tree : @spec.A11yTree?
  mut focus : String?
  announcements : Array[String]
  pending : Array[A11yRequest]
  updates_applied : Array[@spec.A11yUpdate]
}

///|
/// Create an empty `MemoryA11y` bridge.
pub fn MemoryA11y::new() -> MemoryA11y {
  {
    tree: None,
    focus: None,
    announcements: [],
    pending: [],
    updates_applied: [],
  }
}

///|
/// Queue a simulated assistive-technology action against a node.
pub fn MemoryA11y::enqueue_action(self : MemoryA11y, req : A11yRequest) -> Unit {
  self.pending.push(req)
}

///|
/// Return the currently focused accessibility node id.
pub fn MemoryA11y::focused_id(self : MemoryA11y) -> String? {
  self.focus
}

///|
/// Return a copy of all polite/assertive announcements delivered so far.
pub fn MemoryA11y::announced(self : MemoryA11y) -> Array[String] {
  self.announcements.copy()
}

///|
/// Return the number of incremental updates applied.
pub fn MemoryA11y::update_count(self : MemoryA11y) -> Int32 {
  self.updates_applied.length()
}

///|
/// Synchronize a full `@spec.Frame` against any `A11yHost` via incremental diffing.
pub fn sync_frame(
  host : &A11yHost,
  frame : @spec.Frame,
) -> @spec.A11yTree raise @moonapp.AppError {
  let next = @spec.A11yTree::from_frame(frame)
  match host.current_tree() {
    Some(prev) => {
      let patch = prev.diff(next)
      if !patch.is_empty() {
        host.apply_update(patch)
      }
    }
    None =>
      host.apply_update({
        root_id: next.root_id,
        focus_id: next.focus_id,
        upserted: next.nodes,
        removed: [],
        announcements: next.announcements,
      })
  }
  host.set_focus(next.focus_id)
  next
}

///|
pub impl A11yHost for MemoryA11y with fn apply_update(self, update) {
  self.updates_applied.push(update)
  self.focus = update.focus_id
  for msg in update.announcements {
    self.announcements.push(msg)
  }
  self.tree = Some(
    match self.tree {
      Some(prev) => prev.apply(update)
      None =>
        {
          root_id: update.root_id,
          focus_id: update.focus_id,
          announcements: update.announcements,
          nodes: update.upserted,
        }
    },
  )
}

///|
pub impl A11yHost for MemoryA11y with fn set_focus(self, id) {
  self.focus = id
}

///|
pub impl A11yHost for MemoryA11y with fn announce(self, text) {
  if !text.is_empty() {
    self.announcements.push(text)
  }
}

///|
pub impl A11yHost for MemoryA11y with fn drain_actions(self) {
  let out = self.pending.copy()
  self.pending.clear()
  out
}

///|
pub impl A11yHost for MemoryA11y with fn current_tree(self) {
  self.tree
}
