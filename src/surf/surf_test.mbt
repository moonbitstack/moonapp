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
    @moonapp.Event::Ime(@moonapp.Ime::Commit("你好")),
    @moonapp.Event::Resized(1024, 768),
    @moonapp.Event::Focused(false),
  ])
  assert_eq(raw.events.length(), 6)
  assert_eq(bridge.viewport().width, 1024.0)
  assert_eq(bridge.viewport().focused, false)
  assert_eq(
    @surf.from_moonsurf_cursor(@spec.Cursor::ResizeH),
    @moonapp.Cursor::ResizeEW,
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
