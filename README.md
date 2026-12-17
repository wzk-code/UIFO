# uifo

UIFO (Update in and First out / class-level dynamic reordering programmable packet scheduler), version 3.1 — RTL design and QuestaSim simulation directory.

**Paper:**
If you use UIFO, please cite us:
UIFO: Programmable Packet Scheduling with Class-Level Dynamic Reordering, Computer Networks.

@article{WANG2027112988,
title = {UIFO: Programmable packet scheduling with class-level dynamic reordering},
journal = {Computer Networks},
volume = {293},
pages = {112988},
year = {2027},
issn = {1389-1286},
doi = {https://doi.org/10.1016/j.comnet.2026.112988},
url = {https://www.sciencedirect.com/science/article/pii/S1389128626010005},
author = {Zekun Wang and Binghao Yue and Jiangyi Shi and Weitao Pan and Peijun Ma and Yue Hao},
keywords = {Programmable packet scheduling, Dynamic reordering, Hardware scheduler, Priority Queue, Packet Scheduling algorithms}
}

A Grouped Sorting Queue Supporting Dynamic Updates for Timer Management in High-Speed Network Interface Cards, IEEE transactions on Computers.

@ARTICLE{11501942,
  author={Wang, Zekun and Yue, Binghao and Pan, Weitao and Shi, Jiangyi and Hao, Yue},
  journal={IEEE Transactions on Computers}, 
  title={A Grouped Sorting Queue Supporting Dynamic Updates for Timer Management in High-Speed Network Interface Cards}, 
  year={2026},
  volume={75},
  number={7},
  pages={2563-2575},
  keywords={Broadcasting;Broadcast technology;Field programmable gate arrays;Integrated circuits;Circuits;Central Processing Unit;Circuit synthesis;Integrated circuit synthesis;Circuits and systems;Application specific integrated circuits;Priority queue;timer queue;systolic arrays},
  doi={10.1109/TC.2026.3688849}
  }


This directory holds a frozen revision of the UIFO scheduling structure under the `piuo` project (`uifo_top3`, v1.5, Code Freezed). The v1.5 revision splits the original single enqueue port into two independent paths:

- **Class update path** (`update_class_valid_0_i / update_class_id_0_i / update_class_rank_0_i`) writes the UG-PQ: it registers (or refreshes) the rank of a class without touching the element store.
- **Element enqueue path** (`enqueue_ele_valid_0_i / enqueue_ele_id_0_i / enqueue_ele_rank_0_i`) writes the per-class PIFO tree: it carries only the element id and element rank; the class id is forwarded internally from `update_class_id_0_i`.

The design consists of two cooperating stages:

- **Class-level priority queue (UG-PQ)** in `uifo/ug_pq/`: maintains "which class is currently highest priority". It is built from multiple systolic sort blocks plus a shift block, dynamically updating class ranks and returning the minimum-rank class on pop.
- **Per-class PIFO tree (`pifo_class_tree`)** in `uifo/pifo_tree/`: inside the selected class, organizes elements by their element rank into a multi-level PIFO tree for enqueue / dequeue.

The top module `uifo_top3` wires the two together. A class update pushes the class id / class rank into the UG-PQ; an element enqueue pushes the element id / element rank into the PIFO tree under the currently forwarded class id. On dequeue, the UG-PQ first supplies the highest-priority class `first_class_id`, and the corresponding leaf of that class's PIFO tree pops the element.

## Architecture

```
   update_class (class_id, class_rank)        enqueue_ele (ele_id, ele_rank)
            |                                            |
            v                                            v
   +--------------------------------------------------------------+
   |                        uifo_top3 (top)                       |
   |                                                              |
   |   +----------------------+        +------------------------+  |
   |   |        ug_pq         |        |      pifo_class_tree   |  |
   |   |  (class-level PQ)    |        |    (per-class PIFO)    |  |
   |   |  systolic PE x N    |<-------|  ele store / rank tree |  |
   |   |  first_class_id      |        |  dequeue_element_id_o  |  |
   |   +----------+-----------+        +-----------+------------+  |
   |              | first_class_id                 | ele_id       |
   +--------------|--------------------------------|-------------+
                  v                                v
        dequeue: class_id, ele_id   (dequeue_valid_0_o)
```

- **UG-PQ (`uifo/ug_pq/`)**: receives `push_class_id / push_class_prio`, distributes class ranks to systolic PEs; on `pop_valid` it outputs the minimum-rank class `first_class_id_0_o`.
- **PIFO tree (`uifo/pifo_tree/)**: routes each enqueued element by `class_id + element_rank` down the tree; on dequeue it receives `first_class_id` from the top, walks down to the leaf, and pops the element ID.

## Directory layout

```
uifo/
├── uifo_top_tb.sv                 # SystemVerilog testbench (stimulus + output dump)
├── uifo/
│   ├── uifo_top3.v                # Top: integrates UG-PQ and pifo_class_tree (v1.5 dual-port)
│   ├── ug_pq/                     # Class-level update-and-group sorted priority queue
│   │   ├── ug_pq.v                #   UG-PQ top, instantiates multiple systolic PEs
│   │   ├── ug_pq_systolic_block.v #   Systolic sort block (shift / compare / delete; equal rank does not move)
│   │   └── ug_pq_shift_block5.v   #   5-way shift block
│   └── pifo_tree/                 # Per-class multi-level PIFO tree
│       ├── pifo_class_tree.v       #   PIFO tree top (root -> levels -> leaves)
│       ├── tree_class_level.v     #   Class internal node level (class bitmap / routing)
│       ├── tree_level.v           #   Generic internal node level
│       ├── tree_last_level.v      #   Leaf level (single-link list / multi-FIFO dequeue)
│       ├── index_multi_link.v     #   Sorted index linked-list bucket
│       ├── multi_list.v           #   Unsorted group list (packet store, with free list)
│       ├── ram_wapper.v           #   RAM wrapper (index / bucket / free / state tpram select)
│       ├── tpram.v                #   Simple dual-port RAM (init as free-list address chain)
│       ├── sync_fifo.v            #   Synchronous FIFO (free list)
│       ├── simple_fifo.v          #   Generic simple FIFO (reserved; not instantiated in this build)
│       └── ffs.sv                 #   Find-first-set (LSb) detector
└── sim/                           # QuestaSim project and simulation artifacts (see below)
```

## Top-level interface (`uifo_top3`)

Clock / reset:

| Signal | Dir | Width | Description |
|---|---|---|---|
| `clk` | in | 1 | Clock |
| `rst_n` | in | 1 | Active-low asynchronous reset |

Class update path (writes UG-PQ):

| Signal | Dir | Description |
|---|---|---|
| `update_class_valid_0_i` | in | Class update valid |
| `update_class_id_0_i` | in | Class ID (also forwarded internally as `enqueue_class_id_0_i`) |
| `update_class_rank_0_i` | in | Class rank (priority; smaller = higher) |

Element enqueue path (writes PIFO tree):

| Signal | Dir | Description |
|---|---|---|
| `enqueue_ele_valid_0_i` | in | Element enqueue valid |
| `enqueue_ele_id_0_i` | in | Element ID |
| `enqueue_ele_rank_0_i` | in | Element rank (in-class priority) |

Dequeue:

| Signal | Dir | Description |
|---|---|---|
| `dequeue_valid_0_i` | in | Dequeue request valid |
| `dequeue_valid_0_o` | out | Dequeue result valid |
| `dequeue_class_id_0_o` | out | Class ID of the popped element |
| `dequeue_ele_id_0_o` | out | Popped element ID |

Status / control:

| Signal | Dir | Description |
|---|---|---|
| `operation_rdy_o` | out | Pipeline idle, ready to accept a new operation |
| `queue_full_o` | out | Queue full (`&total_count`) |
| `queue_empty_o` | out | Queue empty (`~(|total_count)`) |
| `piuo_overflow_en_0_i` | in | Overflow enable (same with up_pq) |

> Note: `enqueue_class_id_0_i` is an internal wire, driven by `assign enqueue_class_id_0_i = update_class_id_0_i`; it is not a top-level input. `dequeue_ele_rank_0_o` is declared-but-commented out and is not produced.

### Key parameters (`uifo_top3`)

| Parameter | Default | Meaning |
|---|---|---|
| `NUM_of_class` | 256 | Number of classes |
| `NUM_of_class_priority` | 256 | Class rank value space |
| `NUM_of_element` | 65536 | Total queue depth (number of elements) |
| `NUM_of_element_priority` | 256 | Element rank value space |
| `Tree_WIDTH` | 2 | Per-level fan-out (bitmap = 2^Tree_WIDTH) |
| `UG_PIFO_shift_block_M` | 2 | Number of entries carried per UG-PQ shift block |
| `UG_PIFO_PE_NUM` | ceil(`NUM_of_class` / `UG_PIFO_shift_block_M`) | Number of systolic PEs |

Derived widths: `CLASS_ID_W = $clog2(NUM_of_class)`, `CLASS_PRIORITY_W = $clog2(NUM_of_class_priority)`, `ELEME_ID_W = $clog2(NUM_of_element)`, `ELEME_PRIORITY_W = $clog2(NUM_of_element_priority)`, `COUNT_W = $clog2(NUM_of_element)`.

### Internal behavior

- **Counting**: `total_count` increments on `enqueue_ele_valid_0_i & ~queue_full_o` and decrements on `dequeue_valid_0_i & ~queue_empty_o`.
- **Ready handshake**: `operation_rdy_o` is pulled low on `enqueue_ele_valid_0_i | update_class_valid_0_i | dequeue_valid_0_i | ug_pq_pop_r` and released two pipeline stages later by `enqueue_r2 | dequeue_r2 | ug_pq_pop_r2`. Both `enqueue_task` and `dequeue_task` in the testbench `wait(operation_rdy == 1'b1)` before driving.
- **UG-PQ pop**: `ug_pq_pop = class_empty_o`; when the PIFO tree's selected class is empty, the top pops the empty UG-PQ head. `first_class_id` comes from the UG-PQ; `first_class_id_r` latches it on `dequeue_valid_0_i & ~queue_empty_o` and drives `dequeue_class_id_0_o`.

## Module roles

### `uifo/ug_pq/` — Class-level priority queue

- **`ug_pq.v`** (v1.2, "only ug-priority queue", based on rtl5 multi systolic block): UG-PQ top. Accepts `push_class_id / push_class_prio`, distributes class ranks to `PE_NUM` systolic PEs; on `pop_valid` outputs the minimum-rank class `first_class_id_0_o = first_id_o[0]`.
- **`ug_pq_systolic_block.v`** (v1.5, "same rank do not move"): systolic sort block performing push insert, delete-by-ID, and pop-min; it does adjacent compare and right-shift internally; equal ranks do not move. Internally instantiates `shift_block_M` `ug_pq_shift_block5` stages.
- **`ug_pq_shift_block5.v`**: 5-way left/right shift block that cooperates with the systolic block for data shifting (`left/right_shift_id/data/flag` plus push/delete/same_position flags).

### `uifo/pifo_tree/` — Per-class PIFO tree

- **`pifo_class_tree.v`** (v1.1, "last level is multi fifo (single link)"): tree top; routes enqueued elements by `class_id + element_rank` to the proper level; on dequeue it takes `first_class_id` from the top, walks down and pops the element ID at the leaf. `DEPTH = RANK_W / Tree_WIDTH`; middle `tree_level` nodes are generated only when `DEPTH > 2`.
- **`tree_class_level.v`**: class internal node (LEVEL 0), maintains the class state bitmap RAM + child-count RAM and uses `ffs` to select the highest-priority child and forward downward; addressed by `enqueue_class_id_i`.
- **`tree_level.v`**: generic internal node level, rank compare and parent/child cascade (state bitmap RAM + `ffs`).
- **`tree_last_level.v`**: leaf level; instantiates `ram_wapper` + `ffs` + `index_multi_link` (single-link list / multi-FIFO structure) that actually stores and pops element IDs.
- **`index_multi_link.v`** (v1.3): sorted index linked-list bucket (flag / Count / Head Addr / Tail Addr); instantiates `multi_list` for the unsorted packet group list.
- **`multi_list.v`** (v1.1): unsorted group list storing packets without sorting; free addresses are obtained only from `sync_fifo` (free-list FIFO).
- **`ram_wapper.v` / `tpram.v`**: RAM wrapper selects among index (`MEM_FUNC=0`), bucket (`MEM_FUNC=1`), free (`MEM_FUNC=2`), and state (`MEM_FUNC=3`) tpram; when `free_list=1`, `tpram` initializes to an incrementing address chain as the free-address pool.
- **`sync_fifo.v`**: synchronous FIFO used as the free-list address queue inside `multi_list`.
- **`simple_fifo.v`**: generic simple FIFO; compiled into the project but not instantiated anywhere in the tree (reserved).
- **`ffs.sv`**: find-first-set (LSb) detector used by bitmap routing.

## Simulation (QuestaSim-64 10.6c)

> **Simulation tool: QuestaSim-64 10.6c (Mentor Graphics / Siemens EDA).** The `sim/` directory is a pre-built QuestaSim project (`3_1.mpf` / `3_1.cr.mti`); compiled artifacts live in `sim/work/`.

### Testbench (`uifo_top_tb.sv`)

- Clock period `TIME_CYCLE = 2`; testbench scale: `NUM_of_class=16`, `NUM_of_class_priority=4096`, `NUM_of_element=256`, `NUM_of_element_priority=16`, `bitmap_width=4`, `Tree_WIDTH=$clog2(bitmap_width)=2`, `UG_PIFO_shift_block_M=4`, `RANDOM_COUNT=80`.
- The DUT ties the TB `enqueue_valid_i` to both `update_class_valid_0_i` and `enqueue_ele_valid_0_i`, so a single cycle simultaneously updates the class and enqueues the element; `piuo_overflow_en_0_i` is tied to `1'b0`.
- Three stimulus modes, selected by parameter:
  - `RANDOM_TEST = 1`: repeat `RANDOM_COUNT` rounds; each round repeats `UG_PIFO_shift_block_M * UG_PIFO_PE_NUM` random enqueues, forcing dequeue when the bucket fills;
  - `RANDOM_TEST_2 = 1`: repeat `RANDOM_COUNT` rounds of random batch enqueue (`safe_enqueue_once()`, forces dequeue when full) followed by random batch dequeue;
  - `ONE_BY_ONE = 1`: repeat `RANDOM_COUNT=80` rounds, each `enqueue_task` immediately followed by `dequeue_task()` (default mode).
  - A `NORMAL` hand-written case branch exists but is not enabled.
- Stimulus is also written to model files in `sim/`:
  - `sim/enqueue_output.txt`: actually enqueued `class_id | element_id` (`%4h%4h`, hex);
  - `sim/dequeue_output.txt`: actually dequeued `class_id | element_id`.
- The SV testbench itself does not sort or compare; sorted reference files `enqueue_output_sorted.txt` / `dequeue_output_sorted.txt` and the difference files `*_diff.txt` are produced by an external post-processing step. The SV-internal `sorted_keys` / `pairs` / `value_by_id` arrays are declared but not used for checking.

### Common commands (vsim / do script)

```tcl
# from the sim/ directory
vsim -novopt work.uifo_top_tb
do debug.do      # load waveform groups
run -all
```

`sim/restart.txt`: `restart -sv_seed random` + `run -all`, used to re-run with a random seed.

`sim/debug.do` and `sim/debug_enqueue.do` are byte-identical (164 `add wave` entries) and provide grouped waveforms: top-level ports, `systolic_block0`, `class_level`, `last_level`, `index_multi_link`, and `multi_list`. Note: these do files still carry a few legacy v1.4 top-level signal names (e.g. `enqueue_valid_0_i`, `enqueue_class_rank_0_i`) that no longer exist in the v1.5 top; QuestaSim reports harmless `vish-4014` "No objects found" warnings for those stale entries. `sim/transcript` is the console log of the last simulation (per-item write/read prints and enqueue/dequeue count check).

### Last run (ONE_BY_ONE, seed = 44685069 / 0x2a9d70d)

- 80 enqueue / 80 dequeue; stop time 1199 ns; `Errors: 6, Warnings: 0` (the 6 errors are the vish-4014 missing stale wave objects, not RTL failures).
- `enqueue_output_diff.txt` and `dequeue_output_diff.txt` are both 0 bytes (no mismatch).

## Version notes

- `uifo_top3.v` header: v1.5 "two port, update class and enqueue element", Code Freezed, dated 2026/11/16, author Wang Zekun, Xidian University D405. Earlier revisions: v1.0 initial; v1.3 added class pifo-tree; v1.4 added class output.
- Difference vs `test_platform3/uifo`: only the `NUM_of_element` parameter in `uifo_top3.v` differs (this directory = 65536; platform directory = 128); all other files were identical at the pre-v1.5 comparison.
