//*************************************************************************** 
//   Copyright(c)2025, Xidian University D405. 
//   All rights reserved 
// 
//   IP Name         :   Null 
//   File name       :   uifo_top3.v 
//   Module name     :   uifo_top3 
//   Author          :   Wang Zekun 
//   Date            :   2026/11/16
//   Version         :   v1.5
//   Verison History :   v1.5
//   Edited by       :   Wang Zekun 
//   Modification history : v1.0 Initial revision 
//                          v1.3 with class_pifo-tree
//                          v1.4 add class output
//                          v1.5 two port, update class and enqueue element
// ---------------------------------------------------------------------------- 
// Abstract : Integrated UG-PIFO & based on bbq pifo array
//            copy from uifo_top2.v
//            Code Freezed
//----------------------------------------------------------------------------- 
// Programmer's model 
// 
//----------------------------------------------------------------------------- 
//interface list : 
//        
module uifo_top3 #(
    parameter NUM_of_class            = 256,
    parameter NUM_of_class_priority   = 256 ,
    parameter NUM_of_element          = 65536, //Total Depths of Queue
    parameter NUM_of_element_priority = 256 ,

    parameter CLASS_ID_W         = $clog2(NUM_of_class),
    parameter CLASS_PRIORITY_W   = $clog2(NUM_of_class_priority),

    parameter ELEME_ID_W         = $clog2(NUM_of_element),
    parameter ELEME_PRIORITY_W   = $clog2(NUM_of_element_priority),

    parameter Tree_WIDTH         = 2 ,

    parameter UG_PIFO_shift_block_M = 2,
    parameter UG_PIFO_PE_NUM        = ( (1 << CLASS_ID_W) + UG_PIFO_shift_block_M - 1 ) / UG_PIFO_shift_block_M
) (
  //Ports
    input   wire                            clk,
    input   wire                            rst_n,

    //======================================================
    //input   wire                              enqueue_valid_0_i,

    input   wire                              update_class_valid_0_i,
    input   wire    [CLASS_ID_W-1:0]          update_class_id_0_i,
    input   wire    [CLASS_PRIORITY_W-1:0]    update_class_rank_0_i,

    input   wire                              enqueue_ele_valid_0_i,
    input   wire    [ELEME_ID_W-1:0]          enqueue_ele_id_0_i,
    input   wire    [ELEME_PRIORITY_W-1:0]    enqueue_ele_rank_0_i,

    //======================================================
    input   wire                              dequeue_valid_0_i,
    
    //======================================================
    output  wire                              dequeue_valid_0_o,
    output  wire    [CLASS_ID_W-1:0]          dequeue_class_id_0_o,
    output  wire    [ELEME_ID_W-1:0]          dequeue_ele_id_0_o,
    //output  wire    [ELEME_PRIORITY_W-1:0]    dequeue_ele_rank_0_o,

    //======================================================
    output  wire                              operation_rdy_o,
    output  wire                              queue_full_o,
    output  wire                              queue_empty_o,

    input   wire                              piuo_overflow_en_0_i
);

  localparam COUNT_W = $clog2(NUM_of_element);
  
  reg   [COUNT_W -1:0]                      total_count;
  reg                                       operation_rdy_r;
  wire                                      ug_pq_pop;
  reg                                       ug_pq_pop_r;
  reg                                       ug_pq_pop_r2;
  reg                                       enqueue_r;
  reg                                       enqueue_r2;
  reg                                       enqueue_r3;
  reg                                       dequeue_r;
  reg                                       dequeue_r2;
  reg                                       dequeue_r3;
  wire  [CLASS_ID_W-1:0]                    first_class_id;
  reg   [CLASS_ID_W-1:0]                    first_class_id_r;

  wire                                      class_count_rd_en;
  wire  [CLASS_ID_W-1:0]                    class_count_rd_addr;
  wire  [COUNT_W -1:0]                      class_count_rd;

  wire                                      class_count_wr_en;
  wire  [CLASS_ID_W-1:0]                    class_count_wr_addr;
  wire  [COUNT_W -1:0]                      class_count_wr;

  reg   [CLASS_ID_W-1:0]                    enqueue_class_id_r;
  reg   [CLASS_ID_W-1:0]                    dequeue_class_id_r;

  wire                                      class_empty_o;

  wire    [CLASS_ID_W-1:0]                  enqueue_class_id_0_i;

  assign enqueue_class_id_0_i = update_class_id_0_i;

  always @(posedge clk or negedge rst_n) begin
    if(~rst_n) begin
      ug_pq_pop_r           <= 1'b0;
      ug_pq_pop_r2          <= 1'b0;

      enqueue_r             <= 1'b0;
      enqueue_r2            <= 1'b0;
      enqueue_r3            <= 1'b0;

      dequeue_r             <= 1'b0;
      dequeue_r2            <= 1'b0;
      dequeue_r3            <= 1'b0;

      enqueue_class_id_r    <= {CLASS_ID_W{1'b0}};
      dequeue_class_id_r    <= {CLASS_ID_W{1'b0}};
    end
    else begin
      ug_pq_pop_r           <= ug_pq_pop;
      ug_pq_pop_r2          <= ug_pq_pop_r;

      //enqueue_r             <= enqueue_valid_0_i;
      enqueue_r             <= enqueue_ele_valid_0_i | update_class_valid_0_i;
      enqueue_r2            <= enqueue_r;
      enqueue_r3            <= enqueue_r2;

      dequeue_r             <= dequeue_valid_0_i;
      dequeue_r2            <= dequeue_r;
      dequeue_r3            <= dequeue_r2;

      enqueue_class_id_r    <= enqueue_class_id_0_i;
      dequeue_class_id_r    <= first_class_id      ;
    end
  end
  
  always @(posedge clk or negedge rst_n) begin
    if(~rst_n) begin
      total_count       <= {COUNT_W{1'b0}};
    end
    //else if(enqueue_valid_0_i & ~queue_full_o)begin
    else if(enqueue_ele_valid_0_i & ~queue_full_o)begin
      total_count       <= total_count + 1'b1;
    end
    else if(dequeue_valid_0_i & ~queue_empty_o)begin
      total_count       <= total_count - 1'b1;
    end
    else begin
      total_count       <= total_count;
    end
  end

  assign queue_full_o = &total_count;
  assign queue_empty_o = ~(|total_count);

  always @(posedge clk or negedge rst_n) begin
    if(~rst_n) begin
      operation_rdy_r       <= 1'b1;
    end
    //else if(enqueue_valid_0_i | dequeue_valid_0_i | ug_pq_pop_r)begin
    else if(enqueue_ele_valid_0_i | update_class_valid_0_i | dequeue_valid_0_i | ug_pq_pop_r)begin
      operation_rdy_r       <= 1'b0;
    end
    else if(enqueue_r2 | dequeue_r2 | ug_pq_pop_r2)begin
      operation_rdy_r       <= 1'b1;
    end
    else begin
      operation_rdy_r       <= operation_rdy_r;
    end
  end

  assign operation_rdy_o = operation_rdy_r;

  always @(posedge clk or negedge rst_n) begin
    if(~rst_n) begin
      first_class_id_r       <= 'b0;
    end
    else if(dequeue_valid_0_i & ~queue_empty_o)begin
      first_class_id_r       <= first_class_id;
    end
  end

  assign dequeue_class_id_0_o = first_class_id_r;

  ug_pq # (
    .CLASS_ID_WIDTH        (CLASS_ID_W),
    .CLASS_PRIO_WIDTH      (CLASS_PRIORITY_W),
    .shift_block_M         (UG_PIFO_shift_block_M),
    .PE_NUM                (UG_PIFO_PE_NUM)
  )
  u_ug_pq (
    .clk                      (clk),
    .rst_n                    (rst_n),

    //======================================================
    .push_valid_0_i             (update_class_valid_0_i), //        (enqueue_valid_0_i),
    .push_class_id_0_i          (update_class_id_0_i),    //        (enqueue_class_id_0_i),
    .push_class_prio_0_i        (update_class_rank_0_i),  //        (enqueue_class_rank_0_i),
    //======================================================
    .pop_valid_0_i              (ug_pq_pop),

    .first_class_id_0_o         (first_class_id),
    .first_class_prio_0_o       (),

    //======================================================

    .overflow_en_0_i            (piuo_overflow_en_0_i)
  );
  
  assign ug_pq_pop = class_empty_o;
  //============================================================================================

  pifo_class_tree # (
    .RANK_W           (ELEME_PRIORITY_W),
    .Tree_WIDTH       (Tree_WIDTH),
    .CLASS_ID_W       (CLASS_ID_W),
    .ELEME_ID_W       (ELEME_ID_W),
    .COUNT_W          (COUNT_W)
  )
  pifo_class_tree_inst (
    .clk                          (clk),
    .rst_n                        (rst_n),

    //.enqueue_valid_i              (enqueue_valid_0_i),
    .enqueue_valid_i              (enqueue_ele_valid_0_i),
    .enqueue_class_id_i           (enqueue_class_id_0_i),
    .enqueue_element_id_i         (enqueue_ele_id_0_i),
    .enqueue_element_rank_i       (enqueue_ele_rank_0_i),

    .dequeue_i                    (dequeue_valid_0_i),
    .dequeue_class_id_i           (first_class_id),

    .class_empty_o                (class_empty_o),
    .dequeue_element_id_o         (dequeue_ele_id_0_o),
    .dequeue_valid_o              (dequeue_valid_0_o)
  );
/*
  //=====================================================================
  //=====================================================================
  //============================= Monitor ===============================
  //=====================================================================
  //=====================================================================
  reg   [CLASS_ID_W-1:0]          enqueue_class_id_debug_r;
  reg   [CLASS_PRIORITY_W-1:0]    enqueue_class_rank_debug_r;
  reg   [ELEME_ID_W-1:0]          enqueue_ele_id_debug_r;
  reg   [ELEME_PRIORITY_W-1:0]    enqueue_ele_rank_debug_r;

  reg   [CLASS_ID_W-1:0]          dequeue_class_id_debug_r;
  reg   [ELEME_ID_W-1:0]          dequeue_ele_id_debug_r;

  always @(posedge clk or negedge rst_n) begin
    if(~rst_n) begin
      enqueue_class_id_debug_r    <= {CLASS_ID_W{1'b1}};
      enqueue_class_rank_debug_r  <= {CLASS_PRIORITY_W{1'b1}};
      enqueue_ele_id_debug_r      <= {ELEME_ID_W{1'b1}};
      enqueue_ele_rank_debug_r    <= {ELEME_PRIORITY_W{1'b1}};
    end
    else if(enqueue_valid_0_i)begin
      enqueue_class_id_debug_r    <= enqueue_class_id_0_i  ;
      enqueue_class_rank_debug_r  <= enqueue_class_rank_0_i;
      enqueue_ele_id_debug_r      <= enqueue_ele_id_0_i    ;
      enqueue_ele_rank_debug_r    <= enqueue_ele_rank_0_i  ;
    end
  end

  always @(posedge clk or negedge rst_n) begin
    if(~rst_n) begin
      dequeue_class_id_debug_r  <= {CLASS_ID_W{1'b1}};
      dequeue_ele_id_debug_r    <= {ELEME_ID_W{1'b1}};
    end
    else if(dequeue_valid_0_o)begin
      dequeue_ele_id_debug_r    <= dequeue_ele_id_0_o  ;
      dequeue_class_id_debug_r  <= first_class_id_r;
    end

  end

  always @(posedge clk or negedge rst_n) begin
    if(dequeue_valid_0_i | enqueue_valid_0_i)begin
      if(~operation_rdy_o)
        $display("===== [%t]scheduler error 1====\n",$time);
    end

    if(enqueue_valid_0_i)
      if ((enqueue_class_id_debug_r == enqueue_class_id_0_i) && 
          (enqueue_class_rank_debug_r == enqueue_class_rank_0_i) && 
          (enqueue_ele_id_debug_r == enqueue_ele_id_0_i) && 
          (enqueue_ele_rank_debug_r == enqueue_ele_id_0_i)) begin
        $display("===== [%t]scheduler error 2====\n",$time);
      end

    if(dequeue_valid_0_o)begin
      if((dequeue_ele_id_debug_r == dequeue_ele_id_0_o) && (dequeue_class_id_debug_r == dequeue_class_id_0_o) )
        $display("===== [%t]scheduler error 3====\n",$time);
        //#20;
        //$stop;
    end

    if (dequeue_valid_0_i & dequeue_r) begin
        $display("===== [%t]scheduler error 4====\n",$time);
    end
    
  end
  */
  //always @(posedge clk) begin
  //  if(tb_fct_test.u_top_switch.u_uifo_top3.u_ug_pq.u_systolic_block[0].u_systolic_block.right_shift_flag_o[0] == 1'b0)begin
  //    if (total_count != 0) begin
  //      $display("===== [%t]scheduler error 4====\n",$time);
  //      //#20;
  //      //$stop;
  //    end
  //  end
  //end

endmodule