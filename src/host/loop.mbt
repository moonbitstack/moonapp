///|
/// The next event, if one is waiting.
pub fn App::poll(self : App) -> (@moonapp.WindowId, @moonapp.Event)? {
  if poll(self.host) == 0 {
    return None
  }
  Some(self.take_event())
}

///|
/// The next event, waiting at most `timeout` milliseconds. A negative timeout
/// waits until there is one.
pub fn App::wait(
  self : App,
  timeout~ : Int32 = -1,
) -> (@moonapp.WindowId, @moonapp.Event)? {
  if wait(self.host, timeout) == 0 {
    return None
  }
  Some(self.take_event())
}

///|
fn App::take_event(self : App) -> (@moonapp.WindowId, @moonapp.Event) {
  let id = @moonapp.WindowId::{ value: event_window(self.host), }
  let event = self.decode()
  event_release(self.host)
  (id, event)
}

///|
/// Turn the event the backend is holding into an [`Event`].
fn App::decode(self : App) -> @moonapp.Event {
  let host = self.host
  match event_kind(host) {
    0 => @moonapp.Resized(event_i32(host, 0), event_i32(host, 1))
    1 => @moonapp.ScaleChanged(event_f64(host, 0))
    2 => @moonapp.Focused(event_i32(host, 0) != 0)
    3 => @moonapp.CloseRequested
    4 => @moonapp.KeyDown(self.key_event())
    5 => @moonapp.KeyUp(self.key_event())
    6 => @moonapp.Text(event_string(host))
    7 =>
      @moonapp.Ime(
        @moonapp.Preedit(
          event_string(host),
          cursor=event_i32(host, 0),
          anchor=event_i32(host, 1),
        ),
      )
    8 => @moonapp.Ime(@moonapp.Commit(event_string(host)))
    9 => @moonapp.Ime(@moonapp.Enabled)
    10 => @moonapp.Ime(@moonapp.Disabled)
    11 => @moonapp.PointerMoved(event_f64(host, 0), event_f64(host, 1))
    12 => @moonapp.PointerEntered
    13 => @moonapp.PointerLeft
    14 => @moonapp.ButtonDown(mouse_button(event_i32(host, 0)))
    15 => @moonapp.ButtonUp(mouse_button(event_i32(host, 0)))
    16 =>
      @moonapp.Wheel({
        x: event_f64(host, 0),
        y: event_f64(host, 1),
        unit: if event_i32(host, 0) == 0 {
          @moonapp.Line
        } else {
          @moonapp.Pixel
        },
      })
    17 =>
      @moonapp.Gesture(
        if event_i32(host, 0) == 0 {
          @moonapp.Magnify(event_f64(host, 0))
        } else {
          @moonapp.Rotate(event_f64(host, 0))
        },
      )
    _ => @moonapp.Resized(event_i32(host, 0), event_i32(host, 1))
  }
}

///|
fn App::key_event(self : App) -> @moonapp.KeyEvent {
  let host = self.host
  {
    key: @moonapp.Key::from_platform(self.platform, event_i32(host, 0)),
    repeat: event_i32(host, 2) != 0,
    modifiers: @moonapp.Modifiers::from_bits(event_i32(host, 1)),
  }
}

///|
fn mouse_button(code : Int32) -> @moonapp.MouseButton {
  match code {
    0 => Left
    1 => Right
    2 => Middle
    3 => Back
    4 => Forward
    other => Other(other)
  }
}

///|
fn event_string(host : Host) -> String {
  let len = event_text_len(host)
  if len <= 0 {
    return ""
  }
  let buffer = FixedArray::make(len, b'\x00')
  let _ = event_text(host, buffer, len)
  @utf8.decode_lossy(Bytes::from_array(buffer[:]))
}

///|
/// Drive the native event loop according to the `ControlFlow` returned by `handler`.
pub fn App::run_loop(
  self : App,
  handler : ((@moonapp.WindowId, @moonapp.Event)?) -> @moonapp.ControlFlow,
) -> Unit {
  let mut flow : @moonapp.ControlFlow = @moonapp.ControlFlow::Wait
  while !self.is_shutdown() {
    let next = match flow {
      @moonapp.ControlFlow::Exit => break
      @moonapp.ControlFlow::Poll => self.poll()
      @moonapp.ControlFlow::Wait => self.wait(timeout=-1)
      @moonapp.ControlFlow::WaitUntil(ms) => {
        let clamped = if ms < 0L {
          0
        } else if ms > 2147483647L {
          2147483647
        } else {
          ms.to_int()
        }
        self.wait(timeout=clamped)
      }
    }
    flow = handler(next)
  }
}
