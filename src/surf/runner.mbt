// Copyright 2026 Leo Cheng
// SPDX-License-Identifier: Apache-2.0

///|
/// Open adapter driving a `@spec.App` across native desktop or headless hosts.
pub(open) trait SurfHost {
  fn next_events(Self) -> Array[@moonapp.Event]
  fn apply_frame(Self, @spec.Frame) -> Unit raise @moonapp.AppError
  fn should_stop(Self) -> Bool
}

///|
/// Execution summary returned by `run_surf`.
#derive(Eq, Debug)
pub(all) struct LoopStats {
  frames : Int32
  events : Int32
  stopped_by_close : Bool
}

///|
/// Execute one frame step connecting a `SurfHost`, `EventBridge`, and `@spec.App`.
pub fn step_surf(
  host : &SurfHost,
  bridge : EventBridge,
  app : &@spec.App,
  now~ : Double = 0.0,
  dt~ : Double = 0.0,
) -> (@spec.Frame, Int32, Bool) raise @moonapp.AppError {
  let evs = host.next_events()
  let mut close_req = false
  for ev in evs {
    if ev is @moonapp.Event::CloseRequested {
      close_req = true
    }
  }
  let input = bridge.feed(evs, now~, dt~)
  let frame = app.step(input)
  ignore(bridge.diff_a11y(frame))
  host.apply_frame(frame)
  (frame, evs.length(), close_req)
}

///|
/// Drive a `@spec.App` against a `SurfHost` for up to `max_frames` iterations.
pub fn run_surf(
  host : &SurfHost,
  bridge : EventBridge,
  app : &@spec.App,
  max_frames~ : Int32 = 1000,
) -> LoopStats raise @moonapp.AppError {
  let mut frames = 0
  let mut events = 0
  let mut stopped_by_close = false
  while frames < max_frames && !host.should_stop() {
    let (_, count, close_req) = step_surf(
      host,
      bridge,
      app,
      now=frames.to_double() * 0.016,
      dt=0.016,
    )
    frames = frames + 1
    events = events + count
    if close_req {
      stopped_by_close = true
      break
    }
  }
  { frames, events, stopped_by_close, }
}
