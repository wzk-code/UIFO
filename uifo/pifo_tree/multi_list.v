//*************************************************************************** 
//   Copyright(c)2025, Xidian University D405. 
//   All rights reserved 
// 
//   IP Name         :   tpram 
//   File name       :   multi_list.v 
//   Module name     :   multi_list 
//   Author          :   Wang Zekun 
//   Date            :   2025/11/03
//   Version         :   v1.0/v1.1
//   Verison History :   v1.1
//   Edited by       :   Wang Zekun 
//   Modification history : v1.0 Initial revision 
//                          v1.1 add free list parameter to distinguish freelist with other ram
//                               free address only get from sync_fifo
// ---------------------------------------------------------------------------- 
// Abstract : multi list used for store packet without sorting
//            
//----------------------------------------------------------------------------- 
// Programmer's model 
// 
//----------------------------------------------------------------------------- 
//interface list : 
//        
module multi_list #(
    parameter ADDRW = 8,
    parameter DATAW = 16
)(
    input  wire                         clk,
    input  wire                         rst_n,

    input  wire                         wr_en_i,
    input  wire  [DATAW-1:0]            data_a_i,
    output reg   [ADDRW-1:0]            wr_addr_o,

    input  wire                         tail_update_i,
    input  wire  [ADDRW-1:0]            tail_addr_i,

    input  wire                         rd_en_i,
    input  wire  [ADDRW-1:0]            rd_addr_i,
    output wire  [DATAW-1:0]            data_b_o,
    output reg                          data_valid_o,
    output wire  [ADDRW-1:0]            new_head_addr_o,

    output wire                         bucket_full_o
);
  wire  [ADDRW-1:0]                        next_addr_w;

  wire  [ADDRW-1:0]                        next_addr_r;

  wire                                     wr_buf_en;
  wire  [ADDRW-1:0]                        wr_buf_addr;
  wire  [DATAW-1:0]                        wr_buf_data;

  wire                                     wr_list_en;
  wire  [ADDRW-1:0]                        wr_list_addr;
  wire  [ADDRW-1:0]                        wr_list_data;

  wire                                     rd_free_list_en;
  wire  [ADDRW-1:0]                        rd_free_list_data;

  wire                                     rd_buf_en;
  wire  [ADDRW-1:0]                        rd_buf_addr;
  wire  [DATAW-1:0]                        rd_buf_data;

  wire                                     rd_list_en;
  wire  [ADDRW-1:0]                        rd_list_addr;
  wire  [ADDRW-1:0]                        rd_list_data;

  wire                                     wr_free_list_en;
  wire  [ADDRW-1:0]                        wr_free_list_data;
  
  reg   [ADDRW-1:0]                        pre_bucket;  

  reg   [ADDRW-1:0]                        next_addr_w_r;
  
  reg                                      tail_update_r;
  wire  [DATAW-1:0]                        data_a;
  

  wire full;
  wire empty;
  //##############################################################################
  //===============================wirte index logic==============================
  //##############################################################################
  reg wr_en_r;
  reg get_point_r;
  reg latch_release;
  
  always @(posedge clk or negedge rst_n) begin
    if(~rst_n) begin
      get_point_r <= 1'b0;
    end
    else if(wr_en_i & empty) begin
      get_point_r <= 1'b1;//latch get pointer when fifo is empty
    end
    else if(~empty) begin
      get_point_r <= 1'b0;
    end
    else begin
      get_point_r <= get_point_r;
    end
  end


  always @(posedge clk or negedge rst_n) begin
    if(~rst_n) begin
      next_addr_w_r <= 'b0;
    end
    else if (wr_en_r | latch_release)begin
      next_addr_w_r <= next_addr_w;
    end
    else begin
      next_addr_w_r <= next_addr_w_r;
    end
  end
  
  always @(posedge clk or negedge rst_n) begin
    if(~rst_n) begin
      pre_bucket <= 'b0;
      wr_addr_o  <= 'b0;
    end
    else if (wr_en_i)begin
      pre_bucket <= rd_free_list_data;
      wr_addr_o  <= wr_buf_addr;
    end
  end

  //##############################################################################
  //================================read index logic==============================
  //##############################################################################
  always @(posedge clk or negedge rst_n) begin
    if(~rst_n) begin
      tail_update_r <= 1'b0;
      wr_en_r       <= 1'b0;
      latch_release <= 1'b0;
      data_valid_o  <= 1'b0;
    end
    else begin
      tail_update_r <= tail_update_i;
      wr_en_r       <= wr_en_i;
      latch_release <= get_point_r & ~empty;
      data_valid_o  <= rd_buf_en;
    end
  end

  //##############################################################################
  //==================================== store ===================================
  //##############################################################################
  
  assign wr_buf_en   = wr_en_i;
  assign wr_buf_addr = rd_free_list_data;
  assign wr_buf_data = data_a_i;

  assign wr_list_en    = tail_update_i | wr_buf_en;
  assign wr_list_addr  = tail_update_i ? tail_addr_i : pre_bucket;
  assign wr_list_data  = tail_update_i ? pre_bucket : wr_buf_addr;

  assign rd_free_list_en = wr_en_i & ~empty | get_point_r & ~empty;
  //==================================================================

  assign rd_buf_en   = rd_en_i;
  assign rd_buf_addr = rd_addr_i;
  assign data_b_o    = rd_buf_data;

  assign rd_list_en    = rd_buf_en;
  assign rd_list_addr  = rd_buf_addr;
  assign next_addr_r   = rd_list_data;

  assign wr_free_list_en = rd_buf_en;
  assign wr_free_list_data = rd_buf_addr;
  //==================================================================
  
  assign new_head_addr_o = rd_list_data;

    ram_wapper # (
      .MEM_FUNC(1),
      .free_list(0),
      .ADDRW(ADDRW),
      .DATAW(DATAW)
    )
    bucket_data_ram (
      .clk                  (clk),
      .rst_n                (rst_n),
      .wea                  (wr_buf_en),
      .addra                (wr_buf_addr),
      .data_a_i             (wr_buf_data),

      .enb                  (rd_buf_en),
      .addrb                (rd_buf_addr),
      .data_b_o             (rd_buf_data)
    );

    ram_wapper # (
      .MEM_FUNC(1),
      .free_list(0),
      .ADDRW(ADDRW),
      .DATAW(ADDRW)
    )
    bucket_addr_ram (
      .clk                  (clk),
      .rst_n                (rst_n),
      .wea                  (wr_list_en),
      .addra                (wr_list_addr),
      .data_a_i             (wr_list_data),

      .enb                  (rd_list_en),
      .addrb                (rd_list_addr),
      .data_b_o             (rd_list_data)
    );
  
  //##############################################################################
  //================================== free list =================================
  //##############################################################################
  sync_fifo #(
      .free_list(1),
      .ADDRW    (ADDRW),
      .DATAW    (ADDRW)
  ) fifo_inst (
      .clk                (clk),
      .rst_n              (rst_n),

      .write_en           (wr_free_list_en),
      .data_in            (wr_free_list_data),

      .read_en            (rd_free_list_en),
      .data_out           (rd_free_list_data),

      .full               (full),
      .empty              (empty)
  );
  /*
    free_fifo #(
        .WIDTH  (ADDRW),
        .DEPTH  (2**ADDRW)
    ) u_addr_free_fifo (
        .clk     (clk),
        .rst_n   (rst_n),

        .rd_en   (rd_free_list_en),
        .rd_data (rd_free_list_data),

        .wr_en   (wr_free_list_en),
        .wr_data (wr_free_list_data),

        .full    (full), //(addr_free_fifo_full),
        .empty   (empty),//(addr_free_fifo_empty),
        .count_o ()
    );
    */
    assign bucket_full_o = empty;

endmodule