//*************************************************************************** 
//   Copyright(c)2025, Xidian University D405. 
//   All rights reserved 
// 
//   IP Name         :   Null 
//   File name       :   pifo_class_tree.v 
//   Module name     :   pifo_class_tree 
//   Author          :   Wang Zekun 
//   Date            :   2026/01/04
//   Version         :   v1.1
//   Verison History :   v1.0/v1.1
//   Edited by       :   Wang Zekun 
//   Modification history : v1.0 Initial revision 
//                          v1.1 last level is multi fifo(single link)
//
// ---------------------------------------------------------------------------- 
// Abstract : Integrated pifo tree
//----------------------------------------------------------------------------- 
// Programmer's model 
// 
//----------------------------------------------------------------------------- 
//interface list : 
//        
module pifo_class_tree #(
    parameter CLASS_ID_W      = 2,
    parameter RANK_W          = 16,
    parameter Tree_WIDTH      = 2,
    parameter ELEME_ID_W      = 2,
    parameter COUNT_W         = 8
) (
  //Ports
    input   wire                            clk,
    input   wire                            rst_n,

    //======================================================
    input   wire                              enqueue_valid_i,
    input   wire    [CLASS_ID_W-1:0]          enqueue_class_id_i,
    input   wire    [ELEME_ID_W-1:0]          enqueue_element_id_i,
    input   wire    [RANK_W-1:0]              enqueue_element_rank_i,

    //======================================================
    input   wire                              dequeue_i,
    input   wire    [CLASS_ID_W-1:0]          dequeue_class_id_i,

    output  wire                              class_empty_o,
    output  wire    [ELEME_ID_W-1:0]          dequeue_element_id_o,
    output  wire                              dequeue_valid_o
);

  wire                                       root_enqueue_valid;
  wire [CLASS_ID_W-1:0]                      root_enqueue_class_id;
  wire [RANK_W-1:0]                          root_enqueue_rank_trunk;
  wire [ELEME_ID_W-1:0]                      root_enqueue_element_id;
  
  wire                                       root_dequeue_valid;
  wire [CLASS_ID_W-1:0]                      root_dequeue_class_id;

  wire                                       root_next_enqueue;
  wire [CLASS_ID_W+RANK_W-1:0]               root_next_enqueue_rank_trunk;
  wire [ELEME_ID_W-1:0]                      root_next_enqueue_element_id;
  
  wire                                       root_next_dequeue;
  wire [CLASS_ID_W+RANK_W-1:0]               root_next_dequeue_rank_trunk;
  
  assign root_enqueue_valid         = enqueue_valid_i;
  assign root_enqueue_class_id      = enqueue_class_id_i;
  assign root_enqueue_rank_trunk    = enqueue_element_rank_i;
  assign root_enqueue_element_id    = enqueue_element_id_i;

  assign root_dequeue_valid         = dequeue_i;
  assign root_dequeue_class_id      = dequeue_class_id_i;

  //
  tree_class_level # (
    .RANK_W                 (RANK_W),
    .Tree_WIDTH             (Tree_WIDTH),
    .LEVEL                  (0),
    .CLASS_ID_W             (CLASS_ID_W),
    .ELEME_ID_W             (ELEME_ID_W),
    .COUNT_W                (COUNT_W)
  )
  u_tree_class_level (
    .clk                      (clk),
    .rst_n                    (rst_n),

    .enqueue_i                (root_enqueue_valid),
    .enqueue_class_id_i       (root_enqueue_class_id),
    .enqueue_rank_trunk_i     (root_enqueue_rank_trunk),
    .enqueue_element_id_i     (root_enqueue_element_id),

    .dequeue_i                (root_dequeue_valid),
    .dequeue_class_id_i       (root_dequeue_class_id),

    .dequeue_valid_o          (),
    .class_empty_o            (class_empty_o),

    .next_enqueue_o             (root_next_enqueue),
    .next_enqueue_rank_trunk_o  (root_next_enqueue_rank_trunk),
    .next_enqueue_element_id_o  (root_next_enqueue_element_id),

    .next_dequeue_o             (root_next_dequeue),
    .next_dequeue_rank_trunk_o  (root_next_dequeue_rank_trunk)

  );

  localparam DEPTH = RANK_W/Tree_WIDTH;
  localparam LEVEL = 1;//CLASS_ID_W/Tree_WIDTH+1;
  localparam NEXT_LEVEL = LEVEL+1;
  localparam CLASS_REM = ((CLASS_ID_W+RANK_W) % Tree_WIDTH);

  wire                                       level_enqueue                       [0:DEPTH-1];
  wire [CLASS_ID_W+RANK_W-1:0]               level_enqueue_rank_trunk            [0:DEPTH-1];
  wire [ELEME_ID_W-1:0]                      level_enqueue_element_id            [0:DEPTH-1];
  
  wire                                       level_dequeue                       [0:DEPTH-1];
  wire [CLASS_ID_W+RANK_W-1:0]               level_dequeue_rank_trunk            [0:DEPTH-1];

  wire                                       level_next_enqueue                  [0:DEPTH-1];
  wire [CLASS_ID_W+RANK_W-1:0]               level_next_enqueue_rank_trunk       [0:DEPTH-1];
  wire [ELEME_ID_W-1:0]                      level_next_enqueue_element_id       [0:DEPTH-1];
  
  wire                                       level_next_dequeue                  [0:DEPTH-1];
  wire [CLASS_ID_W+RANK_W-1:0]               level_next_dequeue_rank_trunk       [0:DEPTH-1];

  genvar n;
  //generate if(S_REM =CLASS_REM == 0 | CLASS_REM == 1 | CLASS_REM == 2 | CLAS= 3) begin
  generate if(DEPTH>2) begin
    for (n=LEVEL; n<DEPTH-1; n=n+1) begin:level

      if(n==LEVEL) begin
        assign level_enqueue[n]               = root_next_enqueue;
        assign level_enqueue_rank_trunk[n]    = root_next_enqueue_rank_trunk;
        assign level_enqueue_element_id[n]    = root_next_enqueue_element_id;

        assign level_dequeue[n]               = root_next_dequeue;
        assign level_dequeue_rank_trunk[n]    = root_next_dequeue_rank_trunk;
      end
      else begin
        assign level_enqueue[n]               = level_next_enqueue[n-1];
        assign level_enqueue_rank_trunk[n]    = level_next_enqueue_rank_trunk[n-1];
        assign level_enqueue_element_id[n]    = level_next_enqueue_element_id[n-1];

        assign level_dequeue[n]               = level_next_dequeue[n-1];
        assign level_dequeue_rank_trunk[n]    = level_next_dequeue_rank_trunk[n-1];
      end

      tree_level # (
        .CLASS_ID_W             (CLASS_ID_W),
        .RANK_W                 (RANK_W),
        .LEVEL                  (n),
        .Tree_WIDTH             (Tree_WIDTH),
        .ELEME_ID_W             (ELEME_ID_W),
        .COUNT_W                (COUNT_W)
      )
      u_tree_n_level (
        .clk                      (clk),
        .rst_n                    (rst_n),

        .enqueue_i                  (level_enqueue[n]),
        .enqueue_rank_trunk_i       (level_enqueue_rank_trunk[n]),
        .enqueue_element_id_i       (level_enqueue_element_id[n]),

        .dequeue_i                  (level_dequeue[n]),
        .dequeue_rank_trunk_i       (level_dequeue_rank_trunk[n]),

        .next_enqueue_o             (level_next_enqueue[n]),
        .next_enqueue_rank_trunk_o  (level_next_enqueue_rank_trunk[n]),
        .next_enqueue_element_id_o  (level_next_enqueue_element_id[n]),

        .next_dequeue_o             (level_next_dequeue[n]),
        .next_dequeue_rank_trunk_o  (level_next_dequeue_rank_trunk[n]),

        .dequeue_valid_o            ()
      );
      end
    end
    else begin
      assign level_next_enqueue[0]               = root_next_enqueue;
      assign level_next_enqueue_rank_trunk[0]    = root_next_enqueue_rank_trunk;
      assign level_next_enqueue_element_id[0]    = root_next_enqueue_element_id;

      assign level_next_dequeue[0]               = root_next_dequeue;
      assign level_next_dequeue_rank_trunk[0]    = root_next_dequeue_rank_trunk;
    end
  endgenerate

  tree_last_level # (
    .CLASS_ID_W             (CLASS_ID_W),
    .RANK_W                 (RANK_W),
    .LEVEL                  (DEPTH-1),
    .Tree_WIDTH             (Tree_WIDTH),
    .ELEME_ID_W             (ELEME_ID_W),
    .COUNT_W                (COUNT_W)
  )
  u_tree_last_level (
    .clk                      (clk),
    .rst_n                    (rst_n),

    .enqueue_i                  (level_next_enqueue[DEPTH-2]),
    .enqueue_rank_trunk_i       (level_next_enqueue_rank_trunk[DEPTH-2]),
    .enqueue_element_id_i       (level_next_enqueue_element_id[DEPTH-2]),

    .dequeue_i                  (level_next_dequeue[DEPTH-2]),
    .dequeue_rank_trunk_i       (level_next_dequeue_rank_trunk[DEPTH-2]),

    .dequeue_element_id_o       (dequeue_element_id_o),
    .dequeue_valid_o            (dequeue_valid_o)
  );

endmodule
