module tree_level #(
    parameter CLASS_ID_W      = 2,
    parameter RANK_W          = 16,
    parameter Tree_WIDTH      = 4,
    parameter LEVEL           = 1,
    parameter ELEME_ID_W      = 8,
    parameter COUNT_W         = 8,
    parameter NEXT_LEVEL      = LEVEL+1
) (
  //Ports
    input   wire                            clk,
    input   wire                            rst_n,

    //======================================================
    input   wire                                  enqueue_i,
    input   wire    [CLASS_ID_W+RANK_W-1:0]       enqueue_rank_trunk_i,
    input   wire    [ELEME_ID_W-1:0]              enqueue_element_id_i,

    //======================================================
    input   wire                                  dequeue_i,
    input   wire    [CLASS_ID_W+RANK_W-1:0]       dequeue_rank_trunk_i,

    //======================================================
    output   wire                                 next_enqueue_o,
    output   wire   [CLASS_ID_W+RANK_W-1:0]       next_enqueue_rank_trunk_o,
    output   wire   [ELEME_ID_W-1:0]              next_enqueue_element_id_o,

    //======================================================
    output   wire                                 next_dequeue_o,
    //output   wire   [Tree_WIDTH*NEXT_LEVEL-1:0]   next_dequeue_parent_node_o,
    output   wire   [CLASS_ID_W+RANK_W-1:0]       next_dequeue_rank_trunk_o,
    
    //======================================================
    output  wire                              dequeue_valid_o
);
  wire                                      state_rd_en;
  wire  [CLASS_ID_W+Tree_WIDTH*LEVEL-1:0]   state_rd_addr;
  wire  [(1<<Tree_WIDTH) -1:0]              state_rd_parent_rank_pq;

  wire                                      state_wr_en;
  wire  [CLASS_ID_W+Tree_WIDTH*LEVEL-1:0]   state_wr_addr;
  wire  [(1<<Tree_WIDTH) -1:0]              state_wr_parent_rank_pq;

  reg   [CLASS_ID_W+RANK_W-1:0]             enqueue_rank_trunk_r;
  reg   [ELEME_ID_W-1:0]                    enqueue_element_id_r;

  wire  [CLASS_ID_W+Tree_WIDTH*LEVEL-1:0]   parent_node_rank;
  wire  [CLASS_ID_W+Tree_WIDTH*LEVEL-1:0]   parent_node_rank_r;

  wire  [Tree_WIDTH-1:0]                    child_node_rank;
  wire  [Tree_WIDTH-1:0]                    child_node_rank_r;

  wire  [CLASS_ID_W+Tree_WIDTH*LEVEL-1:0]   dequeue_parent_node;
  reg   [CLASS_ID_W+Tree_WIDTH*LEVEL-1:0]   dequeue_parent_node_r;
  reg   [Tree_WIDTH-1:0]                    dequeue_child_rank_r;
  
  reg                                       enqueue_r;
  reg                                       enqueue_r2;
  reg                                       dequeue_r;
  reg                                       dequeue_r2;
  reg                                       dequeue_r3;

  wire  [(1<<Tree_WIDTH) -1:0]              parent_state_update ;
  reg   [(1<<Tree_WIDTH) -1:0]              parent_state_update_r ;
  
  wire                                      last_one;
  wire [Tree_WIDTH-1:0]                     child_rank_lsb;

  wire                                      child_count_rd_en;
  wire  [CLASS_ID_W+Tree_WIDTH*NEXT_LEVEL-1:0]         child_count_rd_addr;
  wire  [COUNT_W -1:0]                      child_count_rd;

  wire                                      child_count_wr_en;
  wire  [CLASS_ID_W+Tree_WIDTH*NEXT_LEVEL-1:0]         child_count_wr_addr;
  wire  [COUNT_W -1:0]                      child_count_wr;

  //=========================================================
  //=========================================================

  assign dequeue_parent_node = {dequeue_rank_trunk_i[CLASS_ID_W+RANK_W-1:RANK_W-Tree_WIDTH*LEVEL]};

  always @(posedge clk or negedge rst_n) begin
    if(~rst_n) begin
      enqueue_r             <= 1'b0;
      enqueue_r2            <= 1'b0;

      dequeue_r             <= 1'b0;
      dequeue_r2            <= 1'b0;
      dequeue_r3            <= 1'b0;
      parent_state_update_r <= 1'b0;
    end
    else begin
      enqueue_r             <= enqueue_i;
      enqueue_r2            <= enqueue_r;

      dequeue_r             <= dequeue_i;
      dequeue_r2            <= dequeue_r;
      dequeue_r3            <= dequeue_r2;
      parent_state_update_r <= parent_state_update;
    end
  end

  always @(posedge clk or negedge rst_n) begin
    if(~rst_n) begin
      enqueue_rank_trunk_r <= {RANK_W{1'b0}};
      enqueue_element_id_r <= {ELEME_ID_W{1'b0}};
    end
    else if (enqueue_i) begin
      enqueue_rank_trunk_r <= enqueue_rank_trunk_i;
      enqueue_element_id_r <= enqueue_element_id_i;
    end
  end

  always @(posedge clk or negedge rst_n) begin
    if(~rst_n) begin
      dequeue_parent_node_r  <= {(Tree_WIDTH*LEVEL){1'b0}};
    end
    else if (dequeue_i) begin
      dequeue_parent_node_r  <= dequeue_parent_node;
    end
  end

  always @(posedge clk or negedge rst_n) begin
    if(~rst_n) begin
      dequeue_child_rank_r  <= {(Tree_WIDTH){1'b0}};
    end
    else if (dequeue_r) begin
      dequeue_child_rank_r  <= child_rank_lsb;
    end
  end

  assign parent_node_rank   = enqueue_rank_trunk_i[CLASS_ID_W+RANK_W-1 : RANK_W-Tree_WIDTH*LEVEL];
  assign parent_node_rank_r = enqueue_rank_trunk_r[CLASS_ID_W+RANK_W-1 : RANK_W-Tree_WIDTH*LEVEL];

  assign child_node_rank    = enqueue_rank_trunk_i[CLASS_ID_W+RANK_W-Tree_WIDTH*LEVEL-1 : RANK_W-Tree_WIDTH*NEXT_LEVEL];
  assign child_node_rank_r  = enqueue_rank_trunk_r[CLASS_ID_W+RANK_W-Tree_WIDTH*LEVEL-1 : RANK_W-Tree_WIDTH*NEXT_LEVEL];

  //===================================================================================
  genvar k;
  generate
    for (k=0; k<(1<<Tree_WIDTH); k=k+1) begin:en_de_one_hot
      assign parent_state_update[k] = enqueue_i & (child_node_rank == k) | (dequeue_r2 & last_one) & (child_rank_lsb == k);
    end
  endgenerate

  //===================================================================================
  
  assign state_rd_en   = enqueue_i | dequeue_i;
  assign state_rd_addr = enqueue_i ? parent_node_rank : dequeue_parent_node;

  assign state_wr_en   = enqueue_r | dequeue_r2;
  assign state_wr_addr = enqueue_r ? parent_node_rank_r : dequeue_parent_node_r;
  assign state_wr_parent_rank_pq = dequeue_r2 ? (~parent_state_update & state_rd_parent_rank_pq) : (parent_state_update_r | state_rd_parent_rank_pq);

  ram_wapper # (
    .MEM_FUNC(3),
    .free_list(0),
    .ADDRW(CLASS_ID_W+Tree_WIDTH*LEVEL),
    .DATAW((1<<Tree_WIDTH))
  )
  parent_state_ram (
    .clk                  (clk),
    .rst_n                (rst_n),

    .wea                  (state_wr_en),
    .addra                (state_wr_addr),
    .data_a_i             (state_wr_parent_rank_pq),

    .enb                  (state_rd_en),
    .addrb                (state_rd_addr),
    .data_b_o             (state_rd_parent_rank_pq)
  );

  //one hot to lsb = rank
  ffs #(
      .WIDTH_LOG(Tree_WIDTH)
  )
  ffs_inst0 (
      .x                (state_rd_parent_rank_pq),
      .lsb              (child_rank_lsb)
  );

  //============================================================================================
  
  assign child_count_rd_en    = enqueue_i | dequeue_r;
  assign child_count_rd_addr  = dequeue_r ? {dequeue_parent_node_r,child_rank_lsb} : {parent_node_rank,child_node_rank};

  assign child_count_wr_en    = enqueue_r | (dequeue_r2 & (|child_count_rd));
  assign child_count_wr_addr  = dequeue_r2 ? {dequeue_parent_node_r,child_rank_lsb} : {parent_node_rank_r,child_node_rank_r};
  assign child_count_wr       = dequeue_r2 ? {child_count_rd - 1'b1} : {child_count_rd + 1'b1};
  
  ram_wapper # (
    .MEM_FUNC(3),
    .free_list(0),
    .ADDRW(CLASS_ID_W+Tree_WIDTH*NEXT_LEVEL),
    .DATAW(COUNT_W)
  )
  child_count_ram (
    .clk                  (clk),
    .rst_n                (rst_n),

    .wea                  (child_count_wr_en),
    .addra                (child_count_wr_addr),
    .data_a_i             (child_count_wr),

    .enb                  (child_count_rd_en),
    .addrb                (child_count_rd_addr),
    .data_b_o             (child_count_rd)
  );

  assign last_one = ~(|child_count_rd[COUNT_W-1:1]) & child_count_rd[0];

  assign dequeue_valid_o = dequeue_r2 & (|child_count_rd);

  //============================================================================================

  assign next_enqueue_o            = enqueue_r2;
  assign next_enqueue_rank_trunk_o = enqueue_rank_trunk_r[CLASS_ID_W+RANK_W-1:0];
  assign next_enqueue_element_id_o = enqueue_element_id_r;
  
  localparam PAD_W =
      (RANK_W > Tree_WIDTH*NEXT_LEVEL) ? (RANK_W-Tree_WIDTH*NEXT_LEVEL) : 0;

  assign next_dequeue_rank_trunk_o =
    {dequeue_parent_node_r, dequeue_child_rank_r, {PAD_W{1'b0}}};

  assign next_dequeue_o            = dequeue_r2;
  //assign next_dequeue_parent_node_o = {{Tree_WIDTH*NEXT_LEVEL}{dequeue_r2}} & {dequeue_parent_node_r,dequeue_child_rank_r};
  //assign next_dequeue_rank_trunk_o = {dequeue_parent_node_r,dequeue_child_rank_r,{(RANK_W-Tree_WIDTH*NEXT_LEVEL){1'b0}}};

endmodule