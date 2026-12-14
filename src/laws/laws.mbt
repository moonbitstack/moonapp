// Copyright 2026 Leo Cheng
// SPDX-License-Identifier: Apache-2.0

///|
/// Clamp a pixel extent to at least `1` physical pixel.
pub fn clamp_pixel_extent(
  v : Int32,
) -> Int32 where {
  proof_ensure: r => r >= 1,
} {
  if v < 1 {
    1
  } else {
    v
  }
}

///|
/// Compute a verified frame byte offset inside `[0, total_bytes]`.
pub fn frame_byte_offset(
  row_base : Int32,
  col_bytes : Int32,
  total_bytes : Int32,
) -> Int32 where {
  proof_require: total_bytes >= 0 &&
  row_base >= 0 &&
  col_bytes >= 0 &&
  row_base <= total_bytes &&
  col_bytes <= total_bytes - row_base,
  proof_ensure: r => r >= 0 && r <= total_bytes,
} {
  row_base + col_bytes
}

///|
/// Clip a non-negative `[start, start + span)` interval into `[0, bound]`, returning the clipped length.
pub fn clip_span(
  start : Int32,
  span : Int32,
  bound : Int32,
) -> Int32 where {
  proof_require: start >= 0 &&
  span >= 0 &&
  bound >= 0 &&
  start <= 1073741823 &&
  span <= 1073741823,
  proof_ensure: r => r >= 0 && r <= bound,
} {
  if start >= bound {
    0
  } else {
    let avail = bound - start
    if span <= avail {
      span
    } else {
      avail
    }
  }
}

///|
/// Clamp an 8-bit colour channel into `[0, 255]`.
pub fn clamp_channel(
  v : Int32,
) -> Int32 where {
  proof_ensure: r => r >= 0 && r <= 255,
} {
  if v < 0 {
    0
  } else if v > 255 {
    255
  } else {
    v
  }
}
