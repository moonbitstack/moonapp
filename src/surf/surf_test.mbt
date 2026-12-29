// Copyright 2026 Leo Cheng
// SPDX-License-Identifier: Apache-2.0

///|
test "EventBridge translates keys, pointer, resize, focus, and IME" {
  let vp = @spec.Viewport::new(800.0, 600.0)
  let bridge = @surf.EventBridge::new(vp)
  let raw = bridge.feed([
    @moonapp.Event::PointerMoved(40.0, 80.0),
    @moonapp.Event::ButtonDown(@moonapp.MouseButton::Left),
    @moonapp.Event::KeyDown({
      key: @moonapp.Key::S,
      repeat: false,
      modifiers: {
        shift: false,
        control: true,
        alt: false,
        meta: false,
        caps_lock: false,
        num_lock: false,
      },
    }),
    @moonapp.Event::Ime(@moonapp.Ime::Preedit("nihao", cursor=5, anchor=2)),
    @moonapp.Event::Ime(@moonapp.Ime::Commit("你好")),
    @moonapp.Event::FileDrop(["a.txt"]),
    @moonapp.Event::Resized(1024, 768),
    @moonapp.Event::Focused(false),
  ])
  assert_eq(raw.events.length(), 8)
  assert_eq(
    raw.events[3],
    @spec.Event::ImePreedit(text="nihao", cursor_start=2, cursor_end=5),
  )
  assert_eq(raw.events[4], @spec.Event::ImeCommit("你好"))
  assert_eq(
    raw.events[5],
    @spec.Event::FileDrop(paths=["a.txt"], x=40.0, y=80.0),
  )
  assert_eq(bridge.viewport().width, 1024.0)
  assert_eq(bridge.viewport().focused, false)
  assert_eq(
    @surf.from_moonsurf_cursor(@spec.Cursor::ResizeH),
    @moonapp.Cursor::ResizeEW,
  )
  assert_eq(
    @surf.to_surface_handle({ kind: @moonapp.Win32, first: 1UL, second: 2UL, }),
    @spec.SurfaceHandle::Win32(hinstance=1UL, hwnd=2UL),
  )
}

///|
test "blit_rgba_to_frame copies RGBA bytes into moonapp Frame" {
  let rgba : Array[Byte] = [b'\x10', b'\x20', b'\x30', b'\xff']
  let frame = @surf.blit_rgba_to_frame(rgba, 1, 1)
  assert_eq(frame.width, 1)
  assert_eq(frame.height, 1)
  let px = frame.at(0, 0)
  assert_eq(px.r, 0x10U)
  assert_eq(px.a, 0xffU)
}

///|
test "EventBridge syncs A11yTree and dispatches accessibility actions" {
  let vp = @spec.Viewport::new(800.0, 600.0)
  let bridge = @surf.EventBridge::new(vp)
  assert_true(bridge.last_a11y_tree() is None)
  assert_eq(bridge.a11y_json(), "")

  let btn_rect = @moonmath.Rect::new(
    @moonmath.Vec2::new(10.0, 20.0),
    @moonmath.Vec2::new(100.0, 40.0),
  )
  let input_rect = @moonmath.Rect::new(
    @moonmath.Vec2::new(10.0, 80.0),
    @moonmath.Vec2::new(200.0, 32.0),
  )
  let frame = @spec.Frame::new(vp, title="A11y Host", semantic=[
    @spec.SemanticNode::new("go", @spec.Button, btn_rect, label="Go"),
    @spec.SemanticNode::new("name", @spec.TextInput, input_rect, label="Name"),
    @spec.SemanticNode::new(
      "off",
      @spec.Button,
      btn_rect,
      label="Off",
      disabled=true,
    ),
    @spec.SemanticNode::new("vol", @spec.Slider, input_rect, label="Volume"),
  ])

  let tree = bridge.sync_a11y(frame)
  assert_true(bridge.last_a11y_tree() is Some(_))
  assert_true(tree.find("go") is Some(_))
  assert_true(bridge.a11y_json().contains("\"role\":\"button\""))

  let click_evs = bridge.dispatch_a11y_action("go", @spec.A11yAction::Click)
  assert_eq(click_evs.length(), 2)
  assert_eq(
    click_evs[0],
    @spec.Event::Pointer(
      kind=@spec.PointerKind::Down,
      x=60.0,
      y=40.0,
      button=Some(@spec.PointerButton::Primary),
      mods=@spec.Modifiers::none(),
    ),
  )

  let val_evs = bridge.dispatch_a11y_action(
    "name",
    @spec.A11yAction::SetValue,
    value="Ada",
  )
  assert_eq(val_evs, [@spec.Event::Text("Ada")])

  let inc_evs = bridge.dispatch_a11y_action("vol", @spec.A11yAction::Increment)
  assert_eq(inc_evs.length(), 2)

  let focus_evs = bridge.dispatch_a11y_action("go", @spec.A11yAction::Focus)
  assert_eq(focus_evs, [@spec.Event::Focus(true)])
  assert_eq(bridge.viewport().focused, true)

  assert_eq(
    bridge.dispatch_a11y_action("off", @spec.A11yAction::Click).length(),
    0,
  )
  assert_eq(
    bridge
    .dispatch_a11y_action("go", @spec.A11yAction::SetValue, value="x")
    .length(),
    0,
  )
  assert_eq(
    bridge.dispatch_a11y_action("missing", @spec.A11yAction::Click).length(),
    0,
  )
}

///|
test "EventBridge forwards IME lifecycle, gesture, drag, touch, and theme events" {
  let vp = @spec.Viewport::new(640.0, 480.0)
  let bridge = @surf.EventBridge::new(vp)
  let raw = bridge.feed([
    @moonapp.Event::Ime(@moonapp.Ime::Enabled),
    @moonapp.Event::Ime(@moonapp.Ime::Disabled),
    @moonapp.Event::Gesture(@moonapp.Gesture::Magnify(1.25)),
    @moonapp.Event::Gesture(@moonapp.Gesture::Rotate(15.0)),
    @moonapp.Event::DragHover(["doc.md"]),
    @moonapp.Event::DragLeave,
    @moonapp.Event::Touch(id=1, x=12.0, y=34.0, pressure=0.5, down=true),
    @moonapp.Event::ThemeChanged(@moonapp.Theme::Dark),
  ])
  assert_eq(raw.events.length(), 8)
  assert_eq(raw.events[0], @spec.Event::ImeEnabled)
  assert_eq(raw.events[1], @spec.Event::ImeDisabled)
  assert_eq(raw.events[5], @spec.Event::DragLeave)
  assert_eq(raw.events[7], @spec.Event::ThemeChanged(@spec.ThemeMode::Dark))
  assert_eq(bridge.viewport().theme, @spec.ThemeMode::Dark)
}

///|
test "blit_bytes_to_frame copies BytesView pixels" {
  let frame = @surf.blit_bytes_to_frame(b"\x01\x02\x03\xff"[:], 1, 1)
  assert_eq(frame.at(0, 0), @moonapp.Rgba::new(1, 2, 3, 255))
}
