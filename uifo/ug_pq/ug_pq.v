//*************************************************************************** 
//   Copyright(c)2025, Xidian University D405. 
//   All rights reserved 
// 
//   IP Name         :   Null 
//   File name       :   ug_pq.v 
//   Module name     :   ug_pq, update & group sorted priority queue
//   Author          :   Wang Zekun 
//   Date            :   2025/12/23
//   Version         :   v1.2
//   Verison History :   v1.0/v1.1/v1.2
//   Edited by       :   Wang Zekun 
//   Modification history : v1.0 Initial revision 
//                          v1.1 modify empty_flag
//                          v1.2 only ug-priority queue
// ---------------------------------------------------------------------------- 
// Abstract : based rtl5 multi systolic block
//            add index ram
//            delete index ram
//            code_freezed 12.24
//
//----------------------------------------------------------------------------- 
// Programmer's model 
// 
//----------------------------------------------------------------------------- 
//interface list : 
//        
module ug_pq #(
    parameter CLASS_ID_WIDTH   = 4,
    parameter CLASS_PRIO_WIDTH = 16,

    parameter shift_block_M  = 16,
    parameter PE_NUM         = 4
) (
    input   wire                            clk,
    input   wire                            rst_n,
                    
    //======================================================
    input   wire                              push_valid_0_i,
    input   wire    [CLASS_ID_WIDTH-1:0]      push_class_id_0_i,
    input   wire    [CLASS_PRIO_WIDTH-1:0]    push_class_prio_0_i,

    //======================================================
    input   wire                              pop_valid_0_i,

    output  wire    [CLASS_ID_WIDTH-1:0]      first_class_id_0_o,
    output  wire    [CLASS_PRIO_WIDTH-1:0]    first_class_prio_0_o,

    input   wire                              overflow_en_0_i

);
  // Parameters

    wire                              push_valid_i          [0:PE_NUM-1];
    wire   [CLASS_ID_WIDTH-1:0]       push_id_i             [0:PE_NUM-1];
    wire   [CLASS_PRIO_WIDTH-1:0]     push_data_i           [0:PE_NUM-1];
    wire                              push_first_valid_i    [0:PE_NUM-1];

    wire   [CLASS_ID_WIDTH-1:0]       delete_id_i           [0:PE_NUM-1];
    wire                              delete_valid_i        [0:PE_NUM-1];
    
    wire                              pop_valid_i           [0:PE_NUM-1];

    wire                              push_valid_o          [0:PE_NUM-1];
    wire   [CLASS_ID_WIDTH-1:0]       push_id_o             [0:PE_NUM-1];
    wire   [CLASS_PRIO_WIDTH-1:0]     push_data_o           [0:PE_NUM-1];
    wire                              push_first_valid_o    [0:PE_NUM-1];

    wire   [CLASS_ID_WIDTH-1:0]       delete_id_o           [0:PE_NUM-1];
    wire                              delete_valid_o        [0:PE_NUM-1];
    
    wire                              pop_valid_o           [0:PE_NUM-1];

    wire                              overflow_en_i         [0:PE_NUM-1];
    wire                              overflow_en_o         [0:PE_NUM-1];

    wire   [CLASS_ID_WIDTH-1:0]       last_temp_id_i        [0:PE_NUM-1];
    wire   [CLASS_PRIO_WIDTH-1:0]     last_temp_data_i      [0:PE_NUM-1];
    wire                              last_temp_flag_i      [0:PE_NUM-1];

    wire   [CLASS_ID_WIDTH-1:0]       first_id_o            [0:PE_NUM-1];
    wire   [CLASS_PRIO_WIDTH-1:0]     first_data_o          [0:PE_NUM-1];
    wire                              first_flag_o          [0:PE_NUM-1];

    //===============================================================

    //assign first_id_0_o         = first_id_o[0];
    //assign first_data_0_o       = first_data_o[0];
    //assign first_flag_0_o       = first_flag_o[0];

    assign first_class_id_0_o   = first_id_o[0];
    assign first_class_prio_0_o = first_data_o[0];

    //==============================================================================
    //=================================== instance =================================
    //==============================================================================
    genvar k;
    generate
      for(k = 0; k <PE_NUM; k=k+1) begin:u_systolic_block

        ug_pq_systolic_block # (
          .ID_WIDTH           (CLASS_ID_WIDTH),
          .VALUE_WIDTH        (CLASS_PRIO_WIDTH),
          .shift_block_M      (shift_block_M)
        )
          u_systolic_block (
        .clk                                (clk),
        .rst_n                              (rst_n),

        .push_id_i                          (push_id_i[k]),
        .push_data_i                        (push_data_i[k]),
        .push_valid_i                       (push_valid_i[k]),
        .push_first_valid_i                 (push_first_valid_i[k]),

        .delete_id_i                        (delete_id_i[k]),
        .delete_valid_i                     (delete_valid_i[k]),

        .pop_valid_i                        (pop_valid_i[k]),

        .overflow_en_i                      (overflow_en_i[k]),

        .push_id_o                          (push_id_o[k]),
        .push_data_o                        (push_data_o[k]),
        .push_valid_o                       (push_valid_o[k]),
        .push_first_valid_o                 (push_first_valid_o[k]),

        .delete_id_o                        (delete_id_o[k]),
        .delete_valid_o                     (delete_valid_o[k]),

        .pop_valid_o                        (pop_valid_o[k]),

        .overflow_en_o                      (overflow_en_o[k]),

        //==========================================================
        .next_first_id_i                    (last_temp_id_i[k]),
        .next_first_data_i                  (last_temp_data_i[k]),
        .next_first_flag_i                  (last_temp_flag_i[k]),

        .first_id_o                         (first_id_o[k]),
        .first_data_o                       (first_data_o[k]),
        .first_flag_o                       (first_flag_o[k])
        );

        if(k==PE_NUM-1)begin
          assign push_valid_i[PE_NUM-1]        = push_valid_o[PE_NUM-2];
          assign push_id_i[PE_NUM-1]           = push_id_o[PE_NUM-2];
          assign push_data_i[PE_NUM-1]         = push_data_o[PE_NUM-2];
          assign push_first_valid_i[PE_NUM-1]  = push_first_valid_o[PE_NUM-2];

          assign delete_id_i[PE_NUM-1]         = delete_id_o[PE_NUM-2];
          assign delete_valid_i[PE_NUM-1]      = delete_valid_o[PE_NUM-2];
          assign pop_valid_i[PE_NUM-1]         = pop_valid_o[PE_NUM-2];

          assign overflow_en_i[PE_NUM-1]       = overflow_en_o[PE_NUM-2];

          assign last_temp_id_i[PE_NUM-1]      = {CLASS_ID_WIDTH{1'b0}};
          assign last_temp_data_i[PE_NUM-1]    = {CLASS_PRIO_WIDTH{1'b1}};
          assign last_temp_flag_i[PE_NUM-1]    = 1'b0;
        end
        else if (k==0) begin
          assign push_valid_i[0]        = push_valid_0_i;
          assign push_id_i[0]           = push_class_id_0_i;
          assign push_data_i[0]         = push_class_prio_0_i;
          assign push_first_valid_i[0]  = 'b0;

          assign delete_id_i[0]         = {CLASS_ID_WIDTH{1'b0}};
          assign delete_valid_i[0]      = 1'b0;
          assign pop_valid_i[0]         = pop_valid_0_i;

          assign overflow_en_i[0]       = overflow_en_0_i;

          assign last_temp_id_i[0]      = first_id_o[1];
          assign last_temp_data_i[0]    = first_data_o[1];
          assign last_temp_flag_i[0]    = first_flag_o[1];

        end
        else begin
          assign push_valid_i[k]        = push_valid_o[k-1];
          assign push_id_i[k]           = push_id_o[k-1];
          assign push_data_i[k]         = push_data_o[k-1];
          assign push_first_valid_i[k]  = push_first_valid_o[k-1];
          
          assign delete_id_i[k]         = delete_id_o[k-1];
          assign delete_valid_i[k]      = delete_valid_o[k-1];
          assign pop_valid_i[k]         = pop_valid_o[k-1];

          assign overflow_en_i[k]       = overflow_en_o[k-1];

          assign last_temp_id_i[k]      = first_id_o[k+1];
          assign last_temp_data_i[k]    = first_data_o[k+1];
          assign last_temp_flag_i[k]    = first_flag_o[k+1];
        end
      end
    endgenerate

endmodule