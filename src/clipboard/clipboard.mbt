// Copyright 2026 Leo Cheng
// SPDX-License-Identifier: Apache-2.0

///|
/// Payload carried on a desktop or headless clipboard.
#derive(Eq, Debug)
pub(all) enum ClipData {
  Text(String)
  Html(String)
  Image(width~ : Int32, height~ : Int32, rgba~ : Bytes)
  Files(Array[String])
  Bytes(mime~ : String, data~ : Bytes)
  Empty
}

///|
/// Open clipboard provider contract implemented by native windows and test doubles.
pub(open) trait Clipboard {
  fn read_text(Self) -> String raise @moonapp.AppError
  fn write_text(Self, String) -> Unit raise @moonapp.AppError
  fn read_data(Self) -> ClipData raise @moonapp.AppError
  fn write_data(Self, ClipData) -> Unit raise @moonapp.AppError
  fn clear(Self) -> Unit raise @moonapp.AppError
}

///|
/// Deterministic in-memory clipboard for headless tests and non-desktop targets.
pub struct MemoryClipboard {
  mut current_data : ClipData
  writes : Array[ClipData]
}

///|
/// Create a `MemoryClipboard` preloaded with optional initial text.
pub fn MemoryClipboard::new(initial~ : String = "") -> MemoryClipboard {
  let current_data = if initial.is_empty() { Empty } else { Text(initial) }
  { current_data, writes: [], }
}

///|
/// Return the currently stored `ClipData` without raising.
pub fn MemoryClipboard::current(self : MemoryClipboard) -> ClipData {
  self.current_data
}

///|
/// Return a copy of all payloads written to this clipboard in order.
pub fn MemoryClipboard::history(self : MemoryClipboard) -> Array[ClipData] {
  self.writes.copy()
}

///|
/// Clear the recorded write history while leaving the current payload intact.
pub fn MemoryClipboard::clear_history(self : MemoryClipboard) -> Unit {
  self.writes.clear()
}

///|
pub impl Clipboard for MemoryClipboard with fn read_text(self) {
  match self.current_data {
    Text(s) | Html(s) => s
    Image(..) | Files(_) | Bytes(..) | Empty => ""
  }
}

///|
pub impl Clipboard for MemoryClipboard with fn write_text(self, text) {
  let data = if text.is_empty() { Empty } else { Text(text) }
  self.current_data = data
  self.writes.push(data)
}

///|
pub impl Clipboard for MemoryClipboard with fn read_data(self) {
  self.current_data
}

///|
pub impl Clipboard for MemoryClipboard with fn write_data(self, data) {
  self.current_data = data
  self.writes.push(data)
}

///|
pub impl Clipboard for MemoryClipboard with fn clear(self) {
  self.current_data = Empty
  self.writes.push(Empty)
}
