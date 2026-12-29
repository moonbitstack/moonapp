///|
test "EventChannel push poll drain and Closable lifecycle" {
  let ch = @moonapp.EventChannel::new(capacity=8)
  assert_true(ch.push(@moonapp.Event::Focused(true)))
  assert_true(ch.push(@moonapp.Event::Resized(800, 600)))
  assert_true(ch.push(@moonapp.Event::CloseRequested))
  match ch.poll() {
    Some(@moonapp.Event::Focused(true)) => ()
    _ => abort("expected Focused(true)")
  }
  let rest = ch.drain(max=8)
  assert_eq(rest.length(), 2)
  assert_true(ch.poll() is None)
  let child = ch.token().child()
  @moonsync.Closable::close_sync(ch)
  assert_true(child.is_cancelled())
  assert_false(ch.push(@moonapp.Event::Focused(false)))
}

///|
test "FrameBox monotonic generation and latest frame visibility" {
  let f0 = @moonapp.Frame::new(2, 2)
  let box = @moonapp.FrameBox::new(f0)
  let g0 = box.generation()
  let f1 = @moonapp.Frame::new(4, 4)
  f1.fill(@moonapp.rgba_white)
  let g1 = box.publish(f1)
  assert_true(g1 > g0)
  assert_eq(box.generation(), g1)
  assert_eq(box.latest().width, 4)
  assert_eq(box.latest().at(0, 0), @moonapp.rgba_white)
}

///|
test "EventLoopProxy wake, take_wake, and Closable lifecycle" {
  let proxy = @moonapp.EventLoopProxy::new(capacity=4)
  assert_true(!proxy.take_wake())
  assert_true(proxy.wake())
  assert_true(proxy.take_wake())
  assert_true(!proxy.take_wake())
  @moonsync.Closable::close_sync(proxy)
  assert_true(!proxy.wake())
}
