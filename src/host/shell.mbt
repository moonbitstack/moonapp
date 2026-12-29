///|
fn to_moonapp_cursor(c : @spec.Cursor) -> @moonapp.Cursor {
  match c {
    @spec.Cursor::Default => @moonapp.Cursor::Default
    @spec.Cursor::Pointer => @moonapp.Cursor::Pointer
    @spec.Cursor::Text => @moonapp.Cursor::Text
    @spec.Cursor::Crosshair => @moonapp.Cursor::Crosshair
    @spec.Cursor::Move => @moonapp.Cursor::Move
    @spec.Cursor::Grab => @moonapp.Cursor::Grab
    @spec.Cursor::ResizeH => @moonapp.Cursor::ResizeEW
    @spec.Cursor::ResizeV => @moonapp.Cursor::ResizeNS
    @spec.Cursor::NotAllowed => @moonapp.Cursor::NotAllowed
    @spec.Cursor::Hidden => @moonapp.Cursor::Hidden
  }
}

///|
/// Execute a declarative `@spec.HostCmd` on this native window.
///
/// Returns `true` if handled directly by `moonapp`, `false` for host commands
/// left to the application shell (such as `OpenUrl`, `Announce`, or OS-level
/// clipboard image writes).
pub fn Window::apply_host_cmd(self : Window, cmd : @spec.HostCmd) -> Bool {
  match cmd {
    @spec.CopyText(text) => {
      self.set_clipboard(text)
      true
    }
    @spec.SetTitle(title) => {
      self.set_title(title)
      true
    }
    @spec.SetCursor(cursor) => {
      self.set_cursor(to_moonapp_cursor(cursor))
      true
    }
    @spec.SetImeAllowed(allowed) => {
      self.set_ime_allowed(allowed)
      true
    }
    @spec.SetImeRect(rect) => {
      let scale = self.scale()
      self.set_ime_area(
        @moonapp.to_extent(rect.min().x.to_double() * scale),
        @moonapp.to_extent(rect.min().y.to_double() * scale),
        @moonapp.to_extent(rect.width().to_double() * scale),
        @moonapp.to_extent(rect.height().to_double() * scale),
      )
      true
    }
    @spec.CloseWindow => {
      self.close()
      true
    }
    @spec.RequestRedraw => true
    @spec.ReadClipboard
    | @spec.WriteClipboardImage(..)
    | @spec.SetFullscreen(_)
    | @spec.SetMaximized(_)
    | @spec.OpenUrl(_)
    | @spec.Announce(_) => false
  }
}

///|
/// Apply title, cursor, IME candidate area, and host commands from a `@spec.Frame`.
pub fn Window::apply_frame_meta(self : Window, frame : @spec.Frame) -> Unit {
  if frame.title is Some(title) {
    self.set_title(title)
  }
  self.set_cursor(to_moonapp_cursor(frame.cursor))
  if frame.ime_cursor_rect is Some(rect) {
    let scale = self.scale()
    self.set_ime_area(
      @moonapp.to_extent(rect.min().x.to_double() * scale),
      @moonapp.to_extent(rect.min().y.to_double() * scale),
      @moonapp.to_extent(rect.width().to_double() * scale),
      @moonapp.to_extent(rect.height().to_double() * scale),
    )
  }
  for cmd in frame.host_cmds {
    ignore(self.apply_host_cmd(cmd))
  }
}

///|
/// Apply frame metadata and return the extracted `@spec.A11yTree` snapshot.
pub fn Window::sync_a11y_frame(
  self : Window,
  frame : @spec.Frame,
) -> @spec.A11yTree {
  self.apply_frame_meta(frame)
  @spec.A11yTree::from_frame(frame)
}

///|
pub impl @clipboard.Clipboard for Window with fn read_text(self) {
  self.clipboard()
}

///|
pub impl @clipboard.Clipboard for Window with fn write_text(self, text) {
  self.set_clipboard(text)
}

///|
pub impl @clipboard.Clipboard for Window with fn read_data(self) {
  let text = self.clipboard()
  if text.is_empty() {
    @clipboard.Empty
  } else {
    @clipboard.Text(text)
  }
}

///|
pub impl @clipboard.Clipboard for Window with fn write_data(self, data) {
  match data {
    @clipboard.Text(s) | @clipboard.Html(s) => self.set_clipboard(s)
    @clipboard.Empty => self.set_clipboard("")
    @clipboard.Image(..) | @clipboard.Files(_) | @clipboard.Bytes(..) =>
      raise @moonapp.AppError::Unavailable(
        "non-text clipboard payload not supported by native host",
      )
  }
}

///|
pub impl @clipboard.Clipboard for Window with fn clear(self) {
  self.set_clipboard("")
}
