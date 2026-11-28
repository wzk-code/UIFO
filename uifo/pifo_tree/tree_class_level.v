module tree_class_level #(
    parameter RANK_W                   = 16,
    parameter Tree_WIDTH               = 4,
    parameter LEVEL                    = 1,
    parameter CLASS_ID_W               = 8,
    parameter ELEME_ID_W               = 8,
    parameter COUNT_W                  = 8,
    parameter NEXT_LEVEL               = LEVEL+1
) (
  //Ports
    input   wire                            clk,
    input   wire                            rst_n,

    //======================================================
    input   wire                                  enqueue_i,
    input   wire    [CLASS_ID_W-1:0]              enqueue_class_id_i,
    input   wire    [RANK_W-1:0]                  enqueue_rank_trunk_i,
    input   wire    [ELEME_ID_W-1:0]              enqueue_element_id_i,

    //======================================================
    input   wire                                  dequeue_i,
    input   wire    [CLASS_ID_W-1:0]              dequeue_class_id_i,
    
    output  wire                                  dequeue_valid_o,
    output  wire                                  class_empty_o,
    
    //======================================================
    output   wire                                 next_enqueue_o,
    output   wire   [CLASS_ID_W+RANK_W-1:0]       next_enqueue_rank_trunk_o,
    output   wire   [ELEME_ID_W-1:0]              next_enqueue_element_id_o,

    //======================================================
    output   wire                                 next_dequeue_o,
    output   wire   [CLASS_ID_W+RANK_W-1:0]       next_dequeue_rank_trunk_o
    
);
  wire                                      state_rd_en;
  wire  [CLASS_ID_W+Tree_WIDTH*LEVEL-1:0]   state_rd_addr;
  wire  [(1<<Tree_WIDTH) -1:0]              state_rd_parent_rank_pq;

  wire                                      state_wr_en;
  wire  [CLASS_ID_W+Tree_WIDTH*LEVEL-1:0]   state_wr_addr;
  wire  [(1<<Tree_WIDTH) -1:0]              state_wr_parent_rank_pq;

  wire  [Tree_WIDTH*LEVEL-1:0]              parent_node_rank;
  wire  [Tree_WIDTH*LEVEL-1:0]              parent_node_rank_r;

  reg   [CLASS_ID_W-1:0]                    enqueue_class_r;
  reg   [RANK_W-1:0]                        enqueue_rank_trunk_r;
  reg   [ELEME_ID_W-1:0]                    enqueue_element_id_r;

  wire  [Tree_WIDTH-1:0]                    child_node_rank;
  wire  [Tree_WIDTH-1:0]                    child_node_rank_r;

  reg   [CLASS_ID_W-1:0]                    dequeue_class_r;
  reg   [Tree_WIDTH-1:0]                    dequeue_child_rank_r;

  wire                                      prefetch;
  reg                                       enqueue_r;
  reg                                       enqueue_r2;
  reg                                       dequeue_r;
  reg                                       dequeue_r2;
  reg                                       dequeue_r3;

  wire  [(1<<Tree_WIDTH) -1:0]              parent_state_update ;
  reg   [(1<<Tree_WIDTH) -1:0]              parent_state_update_r ;
  
  wire                                      last_one;
  wire [Tree_WIDTH-1:0]                     child_rank_lsb;

  wire                                                  child_count_rd_en;
  wire  [CLASS_ID_W+Tree_WIDTH*NEXT_LEVEL-1:0]          child_count_rd_addr;
  wire  [COUNT_W -1:0]                                  child_count_rd_data;

  wire                                                  child_count_wr_en;
  wire  [CLASS_ID_W+Tree_WIDTH*NEXT_LEVEL-1:0]          child_count_wr_addr;
  wire  [COUNT_W -1:0]                                  child_count_wr_data;

  //=========================================================
  //=========================================================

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
      enqueue_class_r      <= {CLASS_ID_W{1'b0}};
      enqueue_rank_trunk_r <= {RANK_W{1'b0}};
      enqueue_element_id_r <= {ELEME_ID_W{1'b0}};
    end
    else if (enqueue_i) begin
      enqueue_class_r      <= enqueue_class_id_i;
      enqueue_rank_trunk_r <= enqueue_rank_trunk_i;
      enqueue_element_id_r <= enqueue_element_id_i;
    end
  end

  always @(posedge clk or negedge rst_n) begin
    if(~rst_n) begin
      dequeue_class_r  <= {CLASS_ID_W{1'b0}};
    end
    else if (dequeue_i) begin
      dequeue_class_r  <= dequeue_class_id_i;
    end
  end

  always @(posedge clk or negedge rst_n) begin
    if(~rst_n) begin
      dequeue_child_rank_r  <= {(1<<Tree_WIDTH){1'b0}};
    end
    else if (dequeue_i) begin
      dequeue_child_rank_r  <= child_rank_lsb;
    end
  end

  assign child_node_rank    = enqueue_rank_trunk_i[RANK_W-Tree_WIDTH*LEVEL-1 : RANK_W-Tree_WIDTH*NEXT_LEVEL];
  assign child_node_rank_r  = enqueue_rank_trunk_r[RANK_W-Tree_WIDTH*LEVEL-1 : RANK_W-Tree_WIDTH*NEXT_LEVEL];

  //===================================================================================
  genvar k;
  generate
    for (k=0; k<(1<<Tree_WIDTH); k=k+1) begin:en_de_one_hot
      assign parent_state_update[k] = (enqueue_i && (child_node_rank == k)) || ((dequeue_r && last_one) && (dequeue_child_rank_r == k));
    end
  endgenerate

  //===================================================================================
  assign prefetch = enqueue_r2 | dequeue_r2;

  assign state_rd_en   = enqueue_i | dequeue_i | prefetch;
  assign state_rd_addr = enqueue_i ? enqueue_class_id_i : dequeue_class_id_i;

  assign state_wr_en   = enqueue_r | dequeue_r;
  assign state_wr_addr = enqueue_r ? enqueue_class_r : dequeue_class_r;
  assign state_wr_parent_rank_pq = dequeue_r ? (~parent_state_update & state_rd_parent_rank_pq) : (parent_state_update_r | state_rd_parent_rank_pq);

  //============================================================================================
  
  assign child_count_rd_en    = dequeue_i | enqueue_i;
  assign child_count_rd_addr  = dequeue_i ? {dequeue_class_id_i,child_rank_lsb} : {enqueue_class_id_i,child_node_rank};

  assign child_count_wr_en    = (dequeue_r & (|child_count_rd_data)) | enqueue_r;
  assign child_count_wr_addr  = dequeue_r ? {dequeue_class_r,child_rank_lsb} : {enqueue_class_r,child_node_rank_r};
  assign child_count_wr_data  = dequeue_r ? {child_count_rd_data - 1'b1} : {child_count_rd_data + 1'b1};
  
  assign class_empty_o = dequeue_r &  (~(|(~parent_state_update & state_rd_parent_rank_pq)));

  assign last_one = ~(|child_count_rd_data[COUNT_W-1:1]) & child_count_rd_data[0];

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
    .data_a_i             (child_count_wr_data),

    .enb                  (child_count_rd_en),
    .addrb                (child_count_rd_addr),
    .data_b_o             (child_count_rd_data)
  );

  assign dequeue_valid_o = dequeue_r2 & (|child_count_rd_data);

  //============================================================================================

  assign next_enqueue_o            = enqueue_r2;
  assign next_enqueue_rank_trunk_o = {enqueue_class_r,enqueue_rank_trunk_r[RANK_W-1:0]};
  assign next_enqueue_element_id_o = enqueue_element_id_r;

  assign next_dequeue_o            = dequeue_r;
  //assign next_dequeue_parent_node_o = {{Tree_WIDTH*NEXT_LEVEL}{dequeue_r2}} & {dequeue_parent_node_r,dequeue_child_rank_r};
  assign next_dequeue_rank_trunk_o = {dequeue_class_r,dequeue_child_rank_r,{(RANK_W-Tree_WIDTH*NEXT_LEVEL){1'b0}}};

endmodule