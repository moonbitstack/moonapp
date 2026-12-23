///|
/// Bounded multi-producer/multi-consumer window event queue with hierarchical cancellation.
pub struct EventChannel {
  queue : @chan.Mpmc[Event]
  cancel : @moonsync.CancelToken
}

///|
/// Create a new `EventChannel` with optional queue `capacity`.
pub fn EventChannel::new(capacity~ : Int32 = 256) -> EventChannel {
  { queue: @chan.Mpmc::new(capacity~), cancel: @moonsync.CancelToken::new(), }
}

///|
/// Push a window `Event` without blocking. Returns `false` if cancelled, closed, or full.
pub fn EventChannel::push(self : EventChannel, ev : Event) -> Bool {
  if self.cancel.is_cancelled() {
    return false
  }
  self.queue.try_send(ev)
}

///|
/// Pop a single `Event` if available.
pub fn EventChannel::poll(self : EventChannel) -> Event? {
  self.queue.try_recv()
}

///|
/// Drain up to `max` queued events in FIFO order.
pub fn EventChannel::drain(
  self : EventChannel,
  max~ : Int32 = 64,
) -> Array[Event] {
  self.queue.recv_batch(max)
}

///|
/// Return the underlying `CancelToken` for child-task propagation.
pub fn EventChannel::token(self : EventChannel) -> @moonsync.CancelToken {
  self.cancel
}

///|
/// Cancel and close the channel.
pub fn EventChannel::close(self : EventChannel) -> Unit {
  self.cancel.cancel()
  self.queue.close()
}

///|
pub impl @moonsync.Closable for EventChannel with fn close_sync(self) {
  self.close()
}

///|
/// Lock-free latest-frame handoff box backed by `moonsync/shm::Blackboard`.
pub struct FrameBox {
  board : @shm.Blackboard[Frame]
}

///|
/// Create a `FrameBox` seeded with an initial `Frame`.
pub fn FrameBox::new(initial : Frame) -> FrameBox {
  { board: @shm.Blackboard::new(initial), }
}

///|
/// Publish a new `Frame`, returning the monotonic generation counter.
pub fn FrameBox::publish(self : FrameBox, frame : Frame) -> Int64 {
  self.board.write(frame)
}

///|
/// Read the latest published `Frame`.
pub fn FrameBox::latest(self : FrameBox) -> Frame {
  self.board.read()
}

///|
/// Return the current monotonic generation counter.
pub fn FrameBox::generation(self : FrameBox) -> Int64 {
  self.board.generation()
}
