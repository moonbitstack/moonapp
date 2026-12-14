// Copyright 2026 Leo Cheng
// SPDX-License-Identifier: Apache-2.0

///|
fn ascii_lower(s : String) -> String {
  let sb = StringBuilder()
  for ch in s {
    let code = ch.to_int()
    if code >= 65 && code <= 90 {
      sb.write_char((code + 32).unsafe_to_char())
    } else {
      sb.write_char(ch)
    }
  }
  sb.to_string()
}

///|
fn file_extension(path : String) -> String {
  let mut last_dot = -1
  let mut last_sep = -1
  for i in 0..<path.length() {
    let code = path[i].to_int()
    if code == 47 || code == 92 {
      last_sep = i
    } else if code == 46 {
      last_dot = i
    }
  }
  if last_dot > last_sep && last_dot + 1 < path.length() {
    ascii_lower(path[last_dot + 1:].to_owned())
  } else {
    ""
  }
}

///|
/// File extension filter for open/save file dialogs.
#derive(Eq, Debug)
pub(all) struct FileFilter {
  name : String
  extensions : Array[String]
}

///|
/// Construct a `FileFilter` with a display `name` and allowed `extensions` (e.g. `["png", "jpg"]`).
pub fn FileFilter::new(name : String, extensions : Array[String]) -> FileFilter {
  { name, extensions, }
}

///|
/// Return `true` when `path` matches one of this filter's extensions (case-insensitive) or `"*"`.
pub fn FileFilter::matches(self : FileFilter, path : String) -> Bool {
  if self.extensions.is_empty() {
    return true
  }
  let ext = file_extension(path)
  for raw in self.extensions {
    let norm = ascii_lower(raw)
    if norm == "*" || norm == ext {
      return true
    }
  }
  false
}

///|
/// Configuration for file and folder chooser dialogs.
#derive(Eq, Debug)
pub(all) struct FileDialogOptions {
  title : String
  directory : String
  default_name : String
  filters : Array[FileFilter]
  multiple : Bool
}

///|
/// Construct a `FileDialogOptions` with sensible defaults.
pub fn FileDialogOptions::new(
  title~ : String = "",
  directory~ : String = "",
  default_name~ : String = "",
  filters~ : Array[FileFilter] = [],
  multiple~ : Bool = false,
) -> FileDialogOptions {
  { title, directory, default_name, filters, multiple, }
}

///|
/// Severity icon shown by a message dialog.
#derive(Eq, Debug)
pub(all) enum MessageLevel {
  Info
  Warning
  Error
}

///|
/// Button set offered by a message dialog.
#derive(Eq, Debug)
pub(all) enum MessageButtons {
  Ok
  OkCancel
  YesNo
  YesNoCancel
}

///|
/// User choice returned by a message dialog.
#derive(Eq, Debug)
pub(all) enum MessageChoice {
  Ok
  Cancel
  Yes
  No
}

///|
/// Configuration for a modal message/confirmation dialog.
#derive(Eq, Debug)
pub(all) struct MessageDialogOptions {
  title : String
  body : String
  level : MessageLevel
  buttons : MessageButtons
}

///|
/// Construct a `MessageDialogOptions`.
pub fn MessageDialogOptions::new(
  title : String,
  body : String,
  level~ : MessageLevel = Info,
  buttons~ : MessageButtons = Ok,
) -> MessageDialogOptions {
  { title, body, level, buttons, }
}

///|
/// Open dialog host contract implemented by native shells and headless test doubles.
pub(open) trait DialogHost {
  fn pick_files(Self, FileDialogOptions) -> Array[String] raise @moonapp.AppError
  fn save_file(Self, FileDialogOptions) -> String? raise @moonapp.AppError
  fn pick_folder(Self, FileDialogOptions) -> String? raise @moonapp.AppError
  fn message(Self, MessageDialogOptions) -> MessageChoice raise @moonapp.AppError
}

///|
/// Deterministic FIFO queue-backed `DialogHost` for headless and cross-target testing.
pub struct HeadlessDialog {
  enforce_filters : Bool
  file_queue : Array[Array[String]]
  save_queue : Array[String?]
  folder_queue : Array[String?]
  choice_queue : Array[MessageChoice]
  recorded_calls : Array[String]
}

///|
/// Create a `HeadlessDialog` with optional filter enforcement.
pub fn HeadlessDialog::new(enforce_filters~ : Bool = true) -> HeadlessDialog {
  {
    enforce_filters,
    file_queue: [],
    save_queue: [],
    folder_queue: [],
    choice_queue: [],
    recorded_calls: [],
  }
}

///|
/// Enqueue a response for the next `pick_files` call.
pub fn HeadlessDialog::enqueue_files(
  self : HeadlessDialog,
  paths : Array[String],
) -> Unit {
  self.file_queue.push(paths)
}

///|
/// Enqueue a response for the next `save_file` call.
pub fn HeadlessDialog::enqueue_save(
  self : HeadlessDialog,
  path : String?,
) -> Unit {
  self.save_queue.push(path)
}

///|
/// Enqueue a response for the next `pick_folder` call.
pub fn HeadlessDialog::enqueue_folder(
  self : HeadlessDialog,
  path : String?,
) -> Unit {
  self.folder_queue.push(path)
}

///|
/// Enqueue a response for the next `message` call.
pub fn HeadlessDialog::enqueue_choice(
  self : HeadlessDialog,
  choice : MessageChoice,
) -> Unit {
  self.choice_queue.push(choice)
}

///|
/// Return the list of dialog operations invoked on this host in order.
pub fn HeadlessDialog::calls(self : HeadlessDialog) -> Array[String] {
  self.recorded_calls.copy()
}

///|
fn matches_any_filter(filters : Array[FileFilter], path : String) -> Bool {
  if filters.is_empty() {
    return true
  }
  for f in filters {
    if f.matches(path) {
      return true
    }
  }
  false
}

///|
pub impl DialogHost for HeadlessDialog with fn pick_files(self, options) {
  self.recorded_calls.push("pick_files:" + options.title)
  if self.file_queue.is_empty() {
    return []
  }
  let raw = self.file_queue.remove(0)
  let filtered : Array[String] = []
  for p in raw {
    if !self.enforce_filters || matches_any_filter(options.filters, p) {
      filtered.push(p)
      if !options.multiple {
        break
      }
    }
  }
  filtered
}

///|
pub impl DialogHost for HeadlessDialog with fn save_file(self, options) {
  self.recorded_calls.push("save_file:" + options.title)
  if self.save_queue.is_empty() {
    return None
  }
  let raw = self.save_queue.remove(0)
  match raw {
    Some(p) =>
      if !self.enforce_filters || matches_any_filter(options.filters, p) {
        Some(p)
      } else {
        None
      }
    None => None
  }
}

///|
pub impl DialogHost for HeadlessDialog with fn pick_folder(self, options) {
  self.recorded_calls.push("pick_folder:" + options.title)
  if self.folder_queue.is_empty() {
    return None
  }
  self.folder_queue.remove(0)
}

///|
pub impl DialogHost for HeadlessDialog with fn message(self, options) {
  self.recorded_calls.push("message:" + options.title)
  if self.choice_queue.is_empty() {
    return Cancel
  }
  self.choice_queue.remove(0)
}
