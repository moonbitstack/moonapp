// Copyright 2026 Leo Cheng
// SPDX-License-Identifier: Apache-2.0

///|
test "moonapp formal laws hold at runtime" {
  assert_eq(@laws.clamp_pixel_extent(0), 1)
  assert_eq(@laws.clamp_pixel_extent(-5), 1)
  assert_eq(@laws.clamp_pixel_extent(128), 128)

  assert_eq(@laws.frame_byte_offset(16, 8, 64), 24)
  assert_eq(@laws.frame_byte_offset(0, 0, 0), 0)

  assert_eq(@laws.clip_span(10, 50, 40), 30)
  assert_eq(@laws.clip_span(50, 10, 40), 0)
  assert_eq(@laws.clip_span(5, 10, 40), 10)

  assert_eq(@laws.clamp_channel(-10), 0)
  assert_eq(@laws.clamp_channel(300), 255)
  assert_eq(@laws.clamp_channel(128), 128)
}
