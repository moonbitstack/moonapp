// Copyright 2026 Leo Cheng
// SPDX-License-Identifier: Apache-2.0

///|
test "MemoryA11y applies incremental diffs, tracks focus, announcements, and actions" {
  let host = @a11y.MemoryA11y::new()
  let vp = @spec.Viewport::new(800.0, 600.0)
  let r = @moonmath.Rect::new(
    @moonmath.Vec2::new(0.0, 0.0),
    @moonmath.Vec2::new(100.0, 32.0),
  )
  let f1 = @spec.Frame::new(vp, semantic=[
    @spec.SemanticNode::new("btn1", @spec.Button, r, label="Save", focused=true),
  ])
  let t1 = try! @a11y.sync_frame(host, f1)
  assert_true(t1.find("btn1") is Some(_))
  assert_eq(host.update_count(), 1)
  assert_eq(host.focused_id(), Some("btn1"))

  let _ = try! @a11y.sync_frame(host, f1)
  assert_eq(host.update_count(), 1)

  let f2 = @spec.Frame::new(vp, semantic=[
    @spec.SemanticNode::new("btn1", @spec.Button, r, label="Saved"),
    @spec.SemanticNode::new("txt", @spec.Text, r, label="Done"),
  ])
  let t2 = try! @a11y.sync_frame(host, f2)
  assert_true(t2.find("txt") is Some(_))
  assert_eq(host.update_count(), 2)

  try! @a11y.A11yHost::announce(host, "File saved")
  assert_eq(host.announced(), ["File saved"])

  host.enqueue_action(@a11y.A11yRequest::new("btn1", @spec.A11yAction::Click))
  let drained = @a11y.A11yHost::drain_actions(host)
  assert_eq(drained.length(), 1)
  assert_eq(drained[0].node_id, "btn1")
  assert_eq(@a11y.A11yHost::drain_actions(host).length(), 0)
}
