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

  assert_true(@laws.logical_to_physical_monotone(100, 200, 2))
  assert_eq(@laws.premultiply_alpha_bounded(200, 128), 100)
  assert_eq(@laws.premultiply_zero_alpha(255), 0)
  assert_eq(@laws.premultiply_full_alpha(173), 173)
  assert_eq(@laws.ime_scaled_coord_non_negative(-5, 2), 0)
  assert_eq(@laws.ime_scaled_coord_non_negative(40, 3), 120)
  assert_eq(@laws.channel_drain_bounded(10, 64), 10)
  assert_eq(@laws.channel_drain_bounded(100, 64), 64)
  assert_eq(@laws.queue_next_index(50, 20, 64), 6)
  assert_eq(@laws.queue_next_index(10, 5, 64), 15)
  assert_eq(@laws.clamp_dimension_range(10, 100, 800), 100)
  assert_eq(@laws.clamp_dimension_range(999, 100, 800), 800)
  assert_eq(@laws.clamp_dimension_range(400, 100, 800), 400)
}
