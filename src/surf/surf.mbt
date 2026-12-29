// Copyright 2026 Leo Cheng
// SPDX-License-Identifier: Apache-2.0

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
/// Compute an incremental `@spec.A11yUpdate` from the previous tree and cache the new tree.
pub fn EventBridge::diff_a11y(
  self : EventBridge,
  frame : @spec.Frame,
) -> @spec.A11yUpdate {
  let next = @spec.A11yTree::from_frame(frame)
  let patch = match self.last_a11y {
    Some(prev) => prev.diff(next)
    None =>
      {
        root_id: next.root_id,
        focus_id: next.focus_id,
        upserted: next.nodes,
        removed: [],
        announcements: next.announcements,
      }
  }
  self.last_a11y = Some(next)
  patch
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
    @moonapp.Event::ThemeChanged(theme) => {
      let mode = to_moonsurf_theme(theme)
      self.viewport = @spec.Viewport::new(
        self.viewport.width,
        self.viewport.height,
        dpr=self.viewport.dpr,
        cols=self.viewport.cols,
        rows=self.viewport.rows,
        theme=mode,
        focused=self.viewport.focused,
      )
      Some(@spec.Event::ThemeChanged(mode))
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
    @moonapp.Event::Ime(@moonapp.Ime::Enabled) => Some(@spec.Event::ImeEnabled)
    @moonapp.Event::Ime(@moonapp.Ime::Disabled) =>
      Some(@spec.Event::ImeDisabled)
    @moonapp.Event::FileDrop(paths) =>
      Some(@spec.Event::FileDrop(paths~, x=self.pointer_x, y=self.pointer_y))
    @moonapp.Event::DragHover(paths) =>
      Some(@spec.Event::DragHover(paths~, x=self.pointer_x, y=self.pointer_y))
    @moonapp.Event::DragLeave => Some(@spec.Event::DragLeave)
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
    @moonapp.Event::Gesture(@moonapp.Gesture::Magnify(scale)) =>
      Some(
        @spec.Event::Gesture(
          kind=@spec.GestureKind::Pinch(scale~),
          x=self.pointer_x,
          y=self.pointer_y,
          mods=self.mods,
        ),
      )
    @moonapp.Event::Gesture(@moonapp.Gesture::Rotate(angle)) =>
      Some(
        @spec.Event::Gesture(
          kind=@spec.GestureKind::Rotate(angle~),
          x=self.pointer_x,
          y=self.pointer_y,
          mods=self.mods,
        ),
      )
    @moonapp.Event::Touch(id~, x~, y~, pressure~, down~) =>
      Some(
        @spec.Event::Touch(
          id~,
          kind=if down {
            @spec.PointerKind::Down
          } else {
            @spec.PointerKind::Up
          },
          x~,
          y~,
          pressure~,
          mods=self.mods,
        ),
      )
    @moonapp.Event::PointerEntered | @moonapp.Event::RawMouseMotion(..) => None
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
