`timescale 1ns/1ps

module tb_fifo_sync;
    localparam integer DATA_WIDTH = 8;
    localparam integer DEPTH = 8;
    localparam integer COUNT_WIDTH = $clog2(DEPTH + 1);

    logic clk = 0, rst_n = 0, wr_en = 0, rd_en = 0;
    logic [DATA_WIDTH-1:0] din = 0, dout;
    logic full, empty;
    logic [COUNT_WIDTH-1:0] count;
    logic [DATA_WIDTH-1:0] model_q[$];
    integer checks = 0;
    integer i;
    logic [DATA_WIDTH-1:0] expected;
    bit accept_read, accept_write;

    fifo_sync #(.DATA_WIDTH(DATA_WIDTH), .DEPTH(DEPTH)) dut (
        .clk(clk), .rst_n(rst_n), .wr_en(wr_en), .rd_en(rd_en),
        .din(din), .dout(dout), .full(full), .empty(empty), .count(count)
    );

    always #5 clk = ~clk;

    task automatic check_state(input string label);
        begin
            if (count !== model_q.size())
                $fatal(1, "%s: count mismatch DUT=%0d model=%0d",
                       label, count, model_q.size());
            if (empty !== (model_q.size() == 0))
                $fatal(1, "%s: empty mismatch", label);
            if (full !== (model_q.size() == DEPTH))
                $fatal(1, "%s: full mismatch", label);
            checks = checks + 3;
        end
    endtask

    task automatic cycle(input bit write_req, input bit read_req,
                         input logic [DATA_WIDTH-1:0] write_data);
        begin
            @(negedge clk);
            wr_en = write_req;
            rd_en = read_req;
            din = write_data;

            accept_read = read_req && (model_q.size() != 0);
            accept_write = write_req &&
                           ((model_q.size() < DEPTH) || accept_read);
            if (accept_read)
                expected = model_q.pop_front();
            if (accept_write)
                model_q.push_back(write_data);

            @(posedge clk);
            #1;
            if (accept_read) begin
                if (dout !== expected)
                    $fatal(1, "Read mismatch expected=%0h actual=%0h",
                           expected, dout);
                checks = checks + 1;
            end
            check_state("cycle");
        end
    endtask

    initial begin
        $dumpfile("fifo_sync.vcd");
        $dumpvars(0, tb_fifo_sync);
        repeat (2) @(posedge clk);
        #1 rst_n = 1;
        check_state("after reset");

        // Underflow request is ignored.
        cycle(0, 1, '0);

        // Fill, then attempt overflow.
        for (i = 0; i < DEPTH; i = i + 1)
            cycle(1, 0, i + 8'h20);
        cycle(1, 0, 8'hEE);

        // Drain in order, then attempt underflow again.
        for (i = 0; i < DEPTH; i = i + 1)
            cycle(0, 1, '0);
        cycle(0, 1, '0);

        // Repeated enqueue/dequeue exercises pointer wrap-around.
        for (i = 0; i < 24; i = i + 1) begin
            cycle(1, 0, i + 8'h40);
            if ((i % 3) == 2) cycle(0, 1, '0);
        end
        while (model_q.size() > 0) cycle(0, 1, '0);

        // Simultaneous read/write at partial occupancy and at full.
        cycle(1, 0, 8'hA1);
        cycle(1, 0, 8'hA2);
        cycle(1, 1, 8'hA3);
        cycle(1, 1, 8'hA4);
        while (model_q.size() > 0) cycle(0, 1, '0);

        // Deterministic pseudo-random request stream (seeded by simulator default).
        for (i = 0; i < 250; i = i + 1)
            cycle($urandom_range(0,1), $urandom_range(0,1), $urandom);
        while (model_q.size() > 0) cycle(0, 1, '0);

        $display("PASS: FIFO checks completed (%0d checks).", checks);
        $finish;
    end
endmodule
