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
/// Stateful translator from native `moonapp` window events to `moonsurf` `RawInput`.
pub struct EventBridge {
  mut viewport : @spec.Viewport
  mut pointer_x : Double
  mut pointer_y : Double
  mut mods : @spec.Modifiers
  mut last_a11y : @spec.A11yTree?
}

///|
/// Create an `EventBridge` initialized with a starting `Viewport`.
pub fn EventBridge::new(vp : @spec.Viewport) -> EventBridge {
  {
    viewport: vp,
    pointer_x: 0.0,
    pointer_y: 0.0,
    mods: @spec.Modifiers::none(),
    last_a11y: None,
  }
}

///|
/// Return the latest tracked `Viewport`.
pub fn EventBridge::viewport(self : EventBridge) -> @spec.Viewport {
  self.viewport
}

///|
/// Extract and cache the `@spec.A11yTree` snapshot from a rendered `Frame`.
pub fn EventBridge::sync_a11y(
  self : EventBridge,
  frame : @spec.Frame,
) -> @spec.A11yTree {
  let tree = @spec.A11yTree::from_frame(frame)
  self.last_a11y = Some(tree)
  tree
}

///|
/// Return the most recently synced `@spec.A11yTree`, if any.
pub fn EventBridge::last_a11y_tree(self : EventBridge) -> @spec.A11yTree? {
  self.last_a11y
}

///|
/// Return canonical JSON for the latest synced `@spec.A11yTree`, or `""` if none.
pub fn EventBridge::a11y_json(self : EventBridge) -> String {
  match self.last_a11y {
    Some(tree) => tree.to_json_string()
    None => ""
  }
}

///|
/// Translate an accessibility action on a cached node into `@spec.Event`s.
pub fn EventBridge::dispatch_a11y_action(
  self : EventBridge,
  node_id : String,
  action : @spec.A11yAction,
  value~ : String = "",
) -> Array[@spec.Event] {
  guard self.last_a11y is Some(tree) else { return [] }
  guard tree.find(node_id) is Some(node) else { return [] }
  if node.state.disabled {
    return []
  }
  let mut supported = false
  for allowed in node.actions {
    if allowed == action {
      supported = true
      break
    }
  }
  if !supported {
    return []
  }
  let cx = node.bounds.origin.x.to_double() +
    node.bounds.size.x.to_double() / 2.0
  let cy = node.bounds.origin.y.to_double() +
    node.bounds.size.y.to_double() / 2.0
  let none_mods = @spec.Modifiers::none()
  match action {
    @spec.A11yAction::Focus => {
      self.viewport = @spec.Viewport::new(
        self.viewport.width,
        self.viewport.height,
        dpr=self.viewport.dpr,
        cols=self.viewport.cols,
        rows=self.viewport.rows,
        theme=self.viewport.theme,
        focused=true,
      )
      [@spec.Event::Focus(true)]
    }
    @spec.A11yAction::Click | @spec.A11yAction::Toggle =>
      [
        @spec.Event::Pointer(
          kind=@spec.PointerKind::Down,
          x=cx,
          y=cy,
          button=Some(@spec.PointerButton::Primary),
          mods=none_mods,
        ),
        @spec.Event::Pointer(
          kind=@spec.PointerKind::Up,
          x=cx,
          y=cy,
          button=Some(@spec.PointerButton::Primary),
          mods=none_mods,
        ),
      ]
    @spec.A11yAction::SetValue => [@spec.Event::Text(value)]
    @spec.A11yAction::Increment =>
      [
        @spec.Event::KeyDown(key=@spec.Key::Up, mods=none_mods, repeat=false),
        @spec.Event::KeyUp(key=@spec.Key::Up, mods=none_mods),
      ]
    @spec.A11yAction::Decrement =>
      [
        @spec.Event::KeyDown(key=@spec.Key::Down, mods=none_mods, repeat=false),
        @spec.Event::KeyUp(key=@spec.Key::Down, mods=none_mods),
      ]
    @spec.A11yAction::Expand =>
      [
        @spec.Event::KeyDown(key=@spec.Key::Enter, mods=none_mods, repeat=false),
        @spec.Event::KeyUp(key=@spec.Key::Enter, mods=none_mods),
      ]
    @spec.A11yAction::Collapse =>
      [
        @spec.Event::KeyDown(
          key=@spec.Key::Escape,
          mods=none_mods,
          repeat=false,
        ),
        @spec.Event::KeyUp(key=@spec.Key::Escape, mods=none_mods),
      ]
    @spec.A11yAction::ScrollIntoView =>
      [@spec.Event::Wheel(dx=0.0, dy=0.0, x=cx, y=cy, mods=none_mods)]
  }
}

///|
/// Translate a single `moonapp` `Event` into a `moonsurf` `Event`, updating bridge state.
pub fn EventBridge::translate(
  self : EventBridge,
  ev : @moonapp.Event,
) -> @spec.Event? {
  match ev {
    @moonapp.Event::Resized(w, h) => {
      let vp = @spec.Viewport::new(
        w.to_double(),
        h.to_double(),
        dpr=self.viewport.dpr,
        cols=w / 8,
        rows=h / 16,
        theme=self.viewport.theme,
        focused=self.viewport.focused,
      )
      self.viewport = vp
      Some(@spec.Event::Resize(vp))
    }
    @moonapp.Event::ScaleChanged(dpr) => {
      let vp = @spec.Viewport::new(
        self.viewport.width,
        self.viewport.height,
        dpr~,
        cols=self.viewport.cols,
        rows=self.viewport.rows,
        theme=self.viewport.theme,
        focused=self.viewport.focused,
      )
      self.viewport = vp
      Some(@spec.Event::Resize(vp))
    }
    @moonapp.Event::Focused(f) => {
      self.viewport = @spec.Viewport::new(
        self.viewport.width,
        self.viewport.height,
        dpr=self.viewport.dpr,
        cols=self.viewport.cols,
        rows=self.viewport.rows,
        theme=self.viewport.theme,
        focused=f,
      )
      Some(@spec.Event::Focus(f))
    }
    @moonapp.Event::CloseRequested => Some(@spec.Event::CloseRequested)
    @moonapp.Event::KeyDown(ke) => {
      self.mods = to_moonsurf_mods(ke.modifiers)
      Some(
        @spec.Event::KeyDown(
          key=to_moonsurf_key(ke.key),
          mods=self.mods,
          repeat=ke.repeat,
        ),
      )
    }
    @moonapp.Event::KeyUp(ke) => {
      self.mods = to_moonsurf_mods(ke.modifiers)
      Some(@spec.Event::KeyUp(key=to_moonsurf_key(ke.key), mods=self.mods))
    }
    @moonapp.Event::Text(s) => Some(@spec.Event::Text(s))
    @moonapp.Event::Ime(@moonapp.Ime::Preedit(text, cursor~, anchor~)) =>
      Some(
        @spec.Event::ImePreedit(text~, cursor_start=anchor, cursor_end=cursor),
      )
    @moonapp.Event::Ime(@moonapp.Ime::Commit(s)) =>
      Some(@spec.Event::ImeCommit(s))
    @moonapp.Event::Ime(_) => None
    @moonapp.Event::FileDrop(paths) =>
      Some(@spec.Event::FileDrop(paths~, x=self.pointer_x, y=self.pointer_y))
    @moonapp.Event::PointerMoved(x, y) => {
      self.pointer_x = x
      self.pointer_y = y
      Some(
        @spec.Event::Pointer(
          kind=@spec.PointerKind::Move,
          x~,
          y~,
          button=None,
          mods=self.mods,
        ),
      )
    }
    @moonapp.Event::PointerLeft =>
      Some(
        @spec.Event::Pointer(
          kind=@spec.PointerKind::Cancel,
          x=self.pointer_x,
          y=self.pointer_y,
          button=None,
          mods=self.mods,
        ),
      )
    @moonapp.Event::ButtonDown(btn) =>
      Some(
        @spec.Event::Pointer(
          kind=@spec.PointerKind::Down,
          x=self.pointer_x,
          y=self.pointer_y,
          button=Some(to_pointer_button(btn)),
          mods=self.mods,
        ),
      )
    @moonapp.Event::ButtonUp(btn) =>
      Some(
        @spec.Event::Pointer(
          kind=@spec.PointerKind::Up,
          x=self.pointer_x,
          y=self.pointer_y,
          button=Some(to_pointer_button(btn)),
          mods=self.mods,
        ),
      )
    @moonapp.Event::Wheel(w) =>
      Some(
        @spec.Event::Wheel(
          dx=w.x,
          dy=w.y,
          x=self.pointer_x,
          y=self.pointer_y,
          mods=self.mods,
        ),
      )
    @moonapp.Event::PointerEntered | @moonapp.Event::Gesture(_) => None
  }
}

///|
/// Convert a batch of `moonapp` events into a `moonsurf` `RawInput`.
pub fn EventBridge::feed(
  self : EventBridge,
  events : Array[@moonapp.Event],
  now~ : Double = 0.0,
  dt~ : Double = 0.0,
) -> @spec.RawInput {
  let out : Array[@spec.Event] = Array(capacity=events.length())
  for ev in events {
    match self.translate(ev) {
      Some(mapped) => out.push(mapped)
      None => ()
    }
  }
  @spec.RawInput::new(self.viewport, now~, dt~, events=out)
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
