# Verification Plan

## Reference model
The testbench uses a SystemVerilog queue as a scoreboard. Accepted reads compare the DUT's registered output with the queue head. Accepted writes append to the queue.

## Directed scenarios
- Reset and initial empty state.
- Read request while empty (ignored).
- Fill to capacity and verify full.
- Write request while full without a simultaneous accepted read (ignored).
- Drain in FIFO order and verify empty.
- Pointer wrap-around through repeated enqueue/dequeue.
- Simultaneous read/write while partially occupied.
- Simultaneous read/write while full (replacement; occupancy remains full).
- Deterministic pseudo-random read/write traffic followed by complete drain.

## Invariants
- Occupancy matches the reference queue and stays within [0, DEPTH].
- `empty` iff occupancy is zero.
- `full` iff occupancy equals DEPTH.
- Output data matches the oldest accepted item on every accepted read.

## Assumptions and limitations
- Single-clock synchronous FIFO; active-low asynchronous reset.
- DEPTH is a power of two (>= 2).
- Read output is registered and holds when no read is accepted.
- Empty reads are ignored; writes to a full FIFO are accepted only when a read is accepted in that cycle.
- Icarus Verilog provides the portable simulation smoke test. This testbench uses directed scenarios and a scoreboard; it does not claim SystemVerilog covergroup coverage, formal proof, timing closure, or silicon validation.
