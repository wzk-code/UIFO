//*************************************************************************** 
//   Copyright(c)2025, Xidian University D405. 
//   All rights reserved 
// 
//   IP Name         :   ram_wapper & multi_list 
//   File name       :   index_multi_link.v 
//   Module name     :   index_multi_link 
//   Author          :   Wang Zekun 
//   Date            :   2025/11/19
//   Version         :   v1.3
//   Verison History :   v1.0/v1.1/v1.2/v1.3
//   Edited by       :   Wang Zekun 
//   Modification history : v1.0 Initial revision 
//                          v1.1 read link from targets id
//                          v1.2 add empty and left_one flag
//                          v1.3 modify parameter
// ---------------------------------------------------------------------------- 
// Abstract : linked list with sorting function
//                     flag        Count       Head Addr   Tail Addr
//                  __________   __________   __________   __________ 
//    index field  |__________| |__________| |__________| |__________|
//
//                    element   next pointer
//                  __________   __________ 
//    bucket field |__________| |__________|
//            
//----------------------------------------------------------------------------- 
// Programmer's model 
// 
//----------------------------------------------------------------------------- 
//interface list : 
//        
module index_multi_link #(
    parameter BUCKET_CAPACITY     = 16, //Total Depths of Queue
    parameter BUCKET_WIDTH        = 4,
    parameter DATAW               = 4
) (
    input   wire                      clk,
    input   wire                      rst_n,

    input   wire                      enqueue_i,
    input   wire  [BUCKET_WIDTH-1:0]  enqueue_link_id_i,
    input   wire  [DATAW-1:0]         data_a_i,

    input   wire                      dequeue_i,
    input   wire  [BUCKET_WIDTH-1:0]  dequeue_link_id_i,
    output  wire  [DATAW-1:0]         data_b_o,
    output  wire                      dequeue_valid_o,

    //input   wire                      update_enable_i,
    //input   wire  [BUCKET_WIDTH-1:0]   update_link_id_i,

    //output  wire                      only_one_left_o,
    output  wire                      list_empty_o,
    output  wire                      bucket_full_o

);
    
  localparam BUCKET_W = $clog2(BUCKET_CAPACITY);
  localparam COUNT_W = BUCKET_W ;
  localparam INDEX_W = 1 + COUNT_W + BUCKET_W + BUCKET_W;
    
  reg   [BUCKET_WIDTH-1:0]           enqueue_link_id_r;
  reg   [BUCKET_WIDTH-1:0]           dequeue_link_id_r;
    
  wire                                              index_rd_en;
  wire  [BUCKET_WIDTH-1:0]                          index_rd_addr;
  wire  [INDEX_W -1:0]                              index_rd_data;
  reg   [INDEX_W -1:0]                              index_rd_data_r;

  wire                                              field_flag_rd;
  wire   [COUNT_W -1:0]                             field_ele_count_rd;
  wire   [BUCKET_W -1:0]                            field_head_addr_rd;
  wire   [BUCKET_W -1:0]                            field_tail_addr_rd;

  wire                                              index_wr_en;
  wire  [BUCKET_WIDTH-1:0]                          index_wr_addr;
  wire  [INDEX_W -1:0]                              index_wr_data;
  reg   [INDEX_W -1:0]                              index_wr_data_r;

  wire                                              field_flag_wr;
  wire   [COUNT_W-1:0]                              field_ele_count_wr;
  wire   [BUCKET_W-1:0]                             field_head_addr_wr;
  wire   [BUCKET_W-1:0]                             field_tail_addr_wr;  
  wire                                              tail_update;

  wire   [BUCKET_W-1:0]                             enqueue_addr;
  wire   [BUCKET_W-1:0]                             new_head_addr;

  reg                                               enqueue_r;
  reg                                               dequeue_r;
  reg                                               dequeue_r2;
  wire                                              data_valid;

  assign dequeue_valid_o = data_valid;
  assign list_empty_o = (~(|field_ele_count_rd[COUNT_W-1:1]) & field_ele_count_rd[0]);
  //assign list_empty_o = dequeue_r2 & ~field_flag_wr;

  always @(posedge clk or negedge rst_n) begin
    if(~rst_n) begin
      enqueue_link_id_r    <= {BUCKET_WIDTH{1'b0}};
    end
    else if(enqueue_i)begin
      enqueue_link_id_r    <= enqueue_link_id_i;
    end
    else begin
      enqueue_link_id_r    <= enqueue_link_id_r;
    end
  end

  always @(posedge clk or negedge rst_n) begin
    if(~rst_n) begin
      dequeue_link_id_r    <= {BUCKET_WIDTH{1'b0}};
    end
    else if(dequeue_i)begin
      dequeue_link_id_r    <= dequeue_link_id_i;
    end
    else begin
      dequeue_link_id_r    <= dequeue_link_id_r;
    end
  end

  always @(posedge clk or negedge rst_n) begin
    if(~rst_n) begin
      enqueue_r     <= 'b0;
      dequeue_r     <= 'b0;
      dequeue_r2    <= 'b0;
      index_rd_data_r    <= {BUCKET_W{1'b0}};
      index_wr_data_r    <= {BUCKET_W{1'b0}};
      //index_rd_wr_conflict_r    <= 'b0;
    end
    else begin
      enqueue_r     <= enqueue_i;
      dequeue_r     <= dequeue_i;
      dequeue_r2    <= dequeue_r & field_flag_rd;
      index_rd_data_r    <= index_rd_data;
      index_wr_data_r    <= index_wr_data;
      //index_rd_wr_conflict_r    <= index_rd_wr_conflict;
    end
  end

  assign index_rd_en = enqueue_i | dequeue_i;
  assign index_wr_en = enqueue_r | dequeue_r2;

  assign index_rd_addr = enqueue_i ? enqueue_link_id_i : dequeue_link_id_i;
  assign index_wr_addr = enqueue_r ? enqueue_link_id_r : dequeue_link_id_r;

  //assign index_rd_wr_conflict = (index_rd_addr == index_wr_addr) & index_rd_en & index_wr_en;

  //assign {field_flag_rd,field_ele_count_rd,field_head_addr_rd,field_tail_addr_rd} = index_rd_wr_conflict_r ? index_wr_data_r : index_rd_data;
  assign {field_flag_rd,field_ele_count_rd,field_head_addr_rd,field_tail_addr_rd} = index_rd_data;

  assign field_flag_wr = |field_ele_count_wr;
  assign field_ele_count_wr = dequeue_r2 ? (field_ele_count_rd - 1'b1) : (field_ele_count_rd + 1'b1);
  assign field_head_addr_wr = field_flag_rd ? (dequeue_r2 ? new_head_addr : field_head_addr_rd) : enqueue_addr;
  assign field_tail_addr_wr = dequeue_r2 ? field_tail_addr_rd : enqueue_addr;
  
  assign index_wr_data = {field_flag_wr,field_ele_count_wr,field_head_addr_wr,field_tail_addr_wr};

  ram_wapper # (
    .MEM_FUNC(0),
    .free_list(0),
    .ADDRW(BUCKET_WIDTH),
    .DATAW(INDEX_W)
  )
  index_ram (
    .clk                  (clk),
    .rst_n                (rst_n),

    .wea                  (index_wr_en),
    .addra                (index_wr_addr),
    .data_a_i             (index_wr_data),

    .enb                  (index_rd_en),
    .addrb                (index_rd_addr),
    .data_b_o             (index_rd_data)
  );

  assign tail_update = enqueue_r & field_flag_rd;

  multi_list # (
    .ADDRW(BUCKET_W),
    .DATAW(DATAW)
  )
  multi_list_inst (
    .clk                    (clk),
    .rst_n                  (rst_n),

    .wr_en_i                (enqueue_i),
    .data_a_i               (data_a_i),
    .wr_addr_o              (enqueue_addr),

    .tail_update_i          (tail_update),
    .tail_addr_i            (field_tail_addr_rd),
    
    .rd_en_i                (dequeue_r & field_flag_rd),
    .rd_addr_i              (field_head_addr_rd),
    .data_b_o               (data_b_o),
    .data_valid_o           (data_valid),
    .new_head_addr_o        (new_head_addr),
    
    .bucket_full_o          (bucket_full_o)
  );

endmodule