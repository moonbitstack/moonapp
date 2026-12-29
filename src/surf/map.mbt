// Copyright 2026 Leo Cheng
// SPDX-License-Identifier: Apache-2.0

///|
/// Convert a `moonapp` key code to a `moonsurf` `Key`.
pub fn to_moonsurf_key(k : @moonapp.Key) -> @spec.Key {
  match k {
    @moonapp.Key::A => @spec.Key::Char('a')
    @moonapp.Key::B => @spec.Key::Char('b')
    @moonapp.Key::C => @spec.Key::Char('c')
    @moonapp.Key::D => @spec.Key::Char('d')
    @moonapp.Key::E => @spec.Key::Char('e')
    @moonapp.Key::F => @spec.Key::Char('f')
    @moonapp.Key::G => @spec.Key::Char('g')
    @moonapp.Key::H => @spec.Key::Char('h')
    @moonapp.Key::I => @spec.Key::Char('i')
    @moonapp.Key::J => @spec.Key::Char('j')
    @moonapp.Key::K => @spec.Key::Char('k')
    @moonapp.Key::L => @spec.Key::Char('l')
    @moonapp.Key::M => @spec.Key::Char('m')
    @moonapp.Key::N => @spec.Key::Char('n')
    @moonapp.Key::O => @spec.Key::Char('o')
    @moonapp.Key::P => @spec.Key::Char('p')
    @moonapp.Key::Q => @spec.Key::Char('q')
    @moonapp.Key::R => @spec.Key::Char('r')
    @moonapp.Key::S => @spec.Key::Char('s')
    @moonapp.Key::T => @spec.Key::Char('t')
    @moonapp.Key::U => @spec.Key::Char('u')
    @moonapp.Key::V => @spec.Key::Char('v')
    @moonapp.Key::W => @spec.Key::Char('w')
    @moonapp.Key::X => @spec.Key::Char('x')
    @moonapp.Key::Y => @spec.Key::Char('y')
    @moonapp.Key::Z => @spec.Key::Char('z')
    @moonapp.Key::Digit0 | @moonapp.Key::Numpad0 => @spec.Key::Char('0')
    @moonapp.Key::Digit1 | @moonapp.Key::Numpad1 => @spec.Key::Char('1')
    @moonapp.Key::Digit2 | @moonapp.Key::Numpad2 => @spec.Key::Char('2')
    @moonapp.Key::Digit3 | @moonapp.Key::Numpad3 => @spec.Key::Char('3')
    @moonapp.Key::Digit4 | @moonapp.Key::Numpad4 => @spec.Key::Char('4')
    @moonapp.Key::Digit5 | @moonapp.Key::Numpad5 => @spec.Key::Char('5')
    @moonapp.Key::Digit6 | @moonapp.Key::Numpad6 => @spec.Key::Char('6')
    @moonapp.Key::Digit7 | @moonapp.Key::Numpad7 => @spec.Key::Char('7')
    @moonapp.Key::Digit8 | @moonapp.Key::Numpad8 => @spec.Key::Char('8')
    @moonapp.Key::Digit9 | @moonapp.Key::Numpad9 => @spec.Key::Char('9')
    @moonapp.Key::Minus | @moonapp.Key::NumpadSubtract => @spec.Key::Char('-')
    @moonapp.Key::Equal => @spec.Key::Char('=')
    @moonapp.Key::BracketLeft => @spec.Key::Char('[')
    @moonapp.Key::BracketRight => @spec.Key::Char(']')
    @moonapp.Key::Backslash => @spec.Key::Char('\\')
    @moonapp.Key::Semicolon => @spec.Key::Char(';')
    @moonapp.Key::Quote => @spec.Key::Char('\'')
    @moonapp.Key::Backquote => @spec.Key::Char('`')
    @moonapp.Key::Comma => @spec.Key::Char(',')
    @moonapp.Key::Period | @moonapp.Key::NumpadDecimal => @spec.Key::Char('.')
    @moonapp.Key::Slash | @moonapp.Key::NumpadDivide => @spec.Key::Char('/')
    @moonapp.Key::NumpadAdd => @spec.Key::Char('+')
    @moonapp.Key::NumpadMultiply => @spec.Key::Char('*')
    @moonapp.Key::Escape => @spec.Key::Escape
    @moonapp.Key::Enter | @moonapp.Key::NumpadEnter => @spec.Key::Enter
    @moonapp.Key::Tab => @spec.Key::Tab
    @moonapp.Key::Space => @spec.Key::Space
    @moonapp.Key::Backspace => @spec.Key::Backspace
    @moonapp.Key::Delete => @spec.Key::Delete
    @moonapp.Key::Insert => @spec.Key::Insert
    @moonapp.Key::Home => @spec.Key::Home
    @moonapp.Key::End => @spec.Key::End
    @moonapp.Key::PageUp => @spec.Key::PageUp
    @moonapp.Key::PageDown => @spec.Key::PageDown
    @moonapp.Key::Left => @spec.Key::Left
    @moonapp.Key::Right => @spec.Key::Right
    @moonapp.Key::Up => @spec.Key::Up
    @moonapp.Key::Down => @spec.Key::Down
    @moonapp.Key::F1 => @spec.Key::F(1)
    @moonapp.Key::F2 => @spec.Key::F(2)
    @moonapp.Key::F3 => @spec.Key::F(3)
    @moonapp.Key::F4 => @spec.Key::F(4)
    @moonapp.Key::F5 => @spec.Key::F(5)
    @moonapp.Key::F6 => @spec.Key::F(6)
    @moonapp.Key::F7 => @spec.Key::F(7)
    @moonapp.Key::F8 => @spec.Key::F(8)
    @moonapp.Key::F9 => @spec.Key::F(9)
    @moonapp.Key::F10 => @spec.Key::F(10)
    @moonapp.Key::F11 => @spec.Key::F(11)
    @moonapp.Key::F12 => @spec.Key::F(12)
    other => @spec.Key::Unknown(other.name())
  }
}

///|
/// Convert `moonapp` modifiers into `moonsurf` `Modifiers`.
pub fn to_moonsurf_mods(m : @moonapp.Modifiers) -> @spec.Modifiers {
  @spec.Modifiers::new(shift=m.shift, ctrl=m.control, alt=m.alt, meta=m.meta)
}

///|
/// Convert a `moonapp.Surface` into `@moonsurf/spec.SurfaceHandle`.
pub fn to_surface_handle(surface : @moonapp.Surface) -> @spec.SurfaceHandle {
  surface.to_surface_handle()
}

///|
/// Map a `moonsurf` cursor shape to a native `moonapp` `Cursor`.
pub fn from_moonsurf_cursor(c : @spec.Cursor) -> @moonapp.Cursor {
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
/// Map a `moonapp` system `Theme` to `@moonsurf/spec.ThemeMode`.
pub fn to_moonsurf_theme(t : @moonapp.Theme) -> @spec.ThemeMode {
  match t {
    @moonapp.Theme::System => @spec.ThemeMode::System
    @moonapp.Theme::Light => @spec.ThemeMode::Light
    @moonapp.Theme::Dark => @spec.ThemeMode::Dark
    @moonapp.Theme::HighContrast => @spec.ThemeMode::HighContrast
  }
}

///|
fn to_pointer_button(b : @moonapp.MouseButton) -> @spec.PointerButton {
  match b {
    @moonapp.MouseButton::Left => @spec.PointerButton::Primary
    @moonapp.MouseButton::Right => @spec.PointerButton::Secondary
    @moonapp.MouseButton::Middle => @spec.PointerButton::Middle
    @moonapp.MouseButton::Back => @spec.PointerButton::Aux(3)
    @moonapp.MouseButton::Forward => @spec.PointerButton::Aux(4)
    @moonapp.MouseButton::Other(n) => @spec.PointerButton::Aux(n)
  }
}

///|
/// Copy an RGBA byte array (e.g. from `moongfx/surf`) into a `moonapp.Frame`.
pub fn blit_rgba_to_frame(
  rgba : Array[Byte],
  width : Int32,
  height : Int32,
) -> @moonapp.Frame {
  let w = if width < 0 { 0 } else { width }
  let h = if height < 0 { 0 } else { height }
  let expected = w * h * 4
  let len = if rgba.length() < expected { rgba.length() } else { expected }
  let bytes = FixedArray::make(expected, b'\x00')
  for i in 0..<len {
    bytes[i] = rgba[i]
  }
  @moonapp.Frame::from_rgba(w, h, bytes)
}

///|
/// Copy a `BytesView` of RGBA pixels into a `moonapp.Frame`.
pub fn blit_bytes_to_frame(
  rgba : BytesView,
  width : Int32,
  height : Int32,
) -> @moonapp.Frame {
  let w = if width < 0 { 0 } else { width }
  let h = if height < 0 { 0 } else { height }
  let expected = w * h * 4
  let len = if rgba.length() < expected { rgba.length() } else { expected }
  let bytes = FixedArray::make(expected, b'\x00')
  for i in 0..<len {
    bytes[i] = rgba[i]
  }
  @moonapp.Frame::from_rgba(w, h, bytes)
}
