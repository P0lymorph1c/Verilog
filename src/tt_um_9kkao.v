/*
 * Copyright (c) 2026 9kkao
 * SPDX-License-Identifier: Apache-2.0
 */

`default_nettype none

module tt_um_9kkao (
    input  wire [7:0] ui_in,    // Dedicated inputs (unused)
    output wire [7:0] uo_out,   // VGA signals
    input  wire [7:0] uio_in,   // Bidirectional pins: input path (unused)
    output wire [7:0] uio_out,  // Bidirectional pins: output path
    output wire [7:0] uio_oe,   // Bidirectional pins: output enable
    input  wire       ena,      // Design enable (unused)
    input  wire       clk,      // 25 MHz clock
    input  wire       rst_n     // Active-low reset
);

    // VGA synchronization signals and pixel coordinates.
    wire hsync;
    wire vsync;
    wire video_active;
    wire [9:0] pix_x;
    wire [9:0] pix_y;

    // Two bits per color channel: R, G, and B.
    wire [1:0] R;
    wire [1:0] G;
    wire [1:0] B;

    // Map the VGA signals to the eight dedicated output pins.
    // uo[7:4] = HSYNC, B0, G0, R0
    // uo[3:0] = VSYNC, B1, G1, R1
    assign uo_out = {hsync, B[0], G[0], R[0],
                     vsync, B[1], G[1], R[1]};

    // The bidirectional pins are not used by this design.
    assign uio_out = 8'b00000000;
    assign uio_oe  = 8'b00000000;

    // Generate VGA timing and pixel coordinates.
    // hvsync_generator uses an active-high reset, so invert rst_n.
    hvsync_generator hvsync_gen (
        .clk        (clk),
        .reset      (~rst_n),
        .hsync      (hsync),
        .vsync      (vsync),
        .display_on (video_active),
        .hpos       (pix_x),
        .vpos       (pix_y)
    );

    // Simple visible test pattern:
    // Red varies with the vertical coordinate,
    // green is held at a low constant level,
    // blue varies with the horizontal coordinate.
    // Force RGB to black outside the visible VGA area.
    assign R = video_active ? {1'b0, pix_y[2]} : 2'b00;
    assign G = video_active ? 2'b01               : 2'b00;
    assign B = video_active ? {1'b0, pix_x[2]} : 2'b00;

    // Mark unused input ports as used to avoid unused-signal warnings.
    wire _unused_ok = &{ena, ui_in, uio_in};

endmodule

`default_nettype wire
