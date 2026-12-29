`timescale 1ns/1ps

module fifo_sync #(
    parameter integer DATA_WIDTH = 8,
    parameter integer DEPTH = 8,
    parameter integer ADDR_WIDTH = $clog2(DEPTH),
    parameter integer COUNT_WIDTH = $clog2(DEPTH + 1)
) (
    input logic clk,
    input logic rst_n,
    input logic wr_en,
    input logic rd_en,
    input logic [DATA_WIDTH-1:0] din,
    output logic [DATA_WIDTH-1:0] dout,
    output logic full,
    output logic empty,
    output logic [COUNT_WIDTH-1:0] count
);

    logic [DATA_WIDTH-1:0] mem [0:DEPTH-1];
    logic [ADDR_WIDTH-1:0] wr_ptr, rd_ptr;

    wire do_read = rd_en && !empty;
    wire do_write = wr_en && (!full || do_read);

    initial begin
        if (DEPTH < 2 || (DEPTH & (DEPTH - 1)) != 0)
            $error("DEPTH must be a power of two and >= 2");
        if (DATA_WIDTH < 1)
            $error("DATA_WIDTH must be >= 1");
        if (ADDR_WIDTH != $clog2(DEPTH))
            $error("ADDR_WIDTH must equal clog2(DEPTH)");
        if (COUNT_WIDTH < $clog2(DEPTH + 1))
            $error("COUNT_WIDTH is too small for DEPTH");
    end

    always_comb begin
        empty = (count == 0);
        full = (count == DEPTH);
    end

    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            wr_ptr <= '0;
            rd_ptr <= '0;
            count <= '0;
            dout <= '0;
        end else begin
            if (do_write) begin
                mem[wr_ptr] <= din;
                wr_ptr <= wr_ptr + 1'b1;
            end
            if (do_read) begin
                dout <= mem[rd_ptr];
                rd_ptr <= rd_ptr + 1'b1;
            end
            case ({do_write, do_read})
                2'b10: count <= count + 1'b1;
                2'b01: count <= count - 1'b1;
                default: count <= count;
            endcase
        end
    end
endmodule
