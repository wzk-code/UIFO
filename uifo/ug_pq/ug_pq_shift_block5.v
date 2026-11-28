//*************************************************************************** 
//   Copyright(c)2025, Xidian University D405. 
//   All rights reserved 
// 
//   IP Name         :   Null 
//   File name       :   ug_pq_shift_block5.v 
//   Module name     :   ug_pq_shift_block5 
//   Author          :   Wang Zekun 
//   Date            :   2025/11/01
//   Version         :   v1.2
//   Verison History :   v1.0/v1.1/v1.2
//   Edited by       :   Wang Zekun 
//   Modification history : v1.0 Initial revision 
//                          v1.1 modify compare_data_flag
//                          v1.2 modify empty_flag based rtl5
// ---------------------------------------------------------------------------- 
// Abstract : shift block for 5
//            
//
//----------------------------------------------------------------------------- 
// Programmer's model 
// 
//----------------------------------------------------------------------------- 
//interface list : 
//        
module ug_pq_shift_block5 #(
    parameter ID_WIDTH = 4,
    parameter VALUE_WIDTH = 8

) (
    input   wire                            clk,
    input   wire                            rst_n,
                    
    input   wire                            push_valid_i,
    input   wire    [ID_WIDTH-1:0]          push_id_i,
    input   wire    [VALUE_WIDTH-1:0]       push_data_i,

    input   wire                            delete_valid_i,
    input   wire    [ID_WIDTH-1:0]          delete_id_i,
    
    input   wire                            overflow_en_i,

    input   wire                            set_i,
    input   wire    [ID_WIDTH-1:0]          set_id_i,
    input   wire    [VALUE_WIDTH-1:0]       set_data_i,

    input   wire                            left_shift_en_i,
    input   wire                            right_shift_en_i,

    input   wire    [ID_WIDTH-1:0]          left_shift_id_i,
    input   wire    [VALUE_WIDTH-1:0]       left_shift_data_i,
    input   wire                            left_shift_flag_i,
    
    input   wire    [ID_WIDTH-1:0]          right_shift_id_i,
    input   wire    [VALUE_WIDTH-1:0]       right_shift_data_i,
    input   wire                            right_shift_flag_i,

    output  wire    [ID_WIDTH-1:0]          left_shift_id_o,
    output  wire    [VALUE_WIDTH-1:0]       left_shift_data_o,
    output  wire                            left_shift_flag_o,

    output  wire    [ID_WIDTH-1:0]          right_shift_id_o,
    output  wire    [VALUE_WIDTH-1:0]       right_shift_data_o,
    output  wire                            right_shift_flag_o,
    
    output  wire                            push_id_flag_o,
    output  wire                            push_data_flag_o,
    output  wire                            delete_id_flag_o,
    output  wire                            same_position_flag_o

);
    wire                        not_empty_flag;
    wire                        push_data_flag;
    wire                        xor_flag;
    wire                        cmp_result;

    reg [ID_WIDTH-1:0]          hold_id_r;
    reg [VALUE_WIDTH-1:0]       hold_data_r;
    reg                         not_empty_flag_r;

    //===========================================================
    // push valid
    assign push_id_flag_o = (push_id_i == hold_id_r) & push_valid_i & not_empty_flag_r;
    assign same_position_flag_o = (push_data_i == hold_data_r) & push_id_flag_o;

    // delete operation
    assign delete_id_flag_o = (delete_id_i == hold_id_r) & delete_valid_i;

    // data smaller than hold data, need left
    //assign empty_flag = (|hold_id_r);
    assign not_empty_flag = not_empty_flag_r;

    assign push_data_flag = (push_data_i[VALUE_WIDTH-2:0] < hold_data_r[VALUE_WIDTH-2:0]);
    
    assign xor_flag = push_data_i[VALUE_WIDTH-1] ^ hold_data_r[VALUE_WIDTH-1];//yihuo

    assign cmp_result = xor_flag
                        ? (overflow_en_i ~^ push_data_i[VALUE_WIDTH-1]) //tonghuo
                        : push_data_flag;

    //assign cmp_result = (push_data_i[VALUE_WIDTH-1:0] < hold_data_r[VALUE_WIDTH-1:0]);

    assign push_data_flag_o = not_empty_flag ? cmp_result & push_valid_i : push_valid_i;

    //===========================================================
    // hold modify

    always @(posedge clk or negedge rst_n) begin
        if (~rst_n) begin
            hold_id_r    <= {ID_WIDTH{1'b0}};
            hold_data_r  <= {VALUE_WIDTH{1'b1}};
            not_empty_flag_r <= 1'b0;
        end
        // set
        else if (set_i) begin
            hold_id_r    <= set_id_i;
            hold_data_r  <= set_data_i;
            not_empty_flag_r <= set_i;
        end
        //left in
        else if (left_shift_en_i) begin
            hold_id_r    <= left_shift_id_i;
            hold_data_r  <= left_shift_data_i;
            not_empty_flag_r <= left_shift_flag_i;
        end
        else if (right_shift_en_i) begin
            hold_id_r    <= right_shift_id_i;
            hold_data_r  <= right_shift_data_i;
            not_empty_flag_r <= right_shift_flag_i;
        end
        else begin
            hold_id_r    <= hold_id_r  ;
            hold_data_r  <= hold_data_r;
            not_empty_flag_r <= not_empty_flag_r;
        end
    end
    
    //===========================================================
    // shift right, only register and id valid
    // 
    assign left_shift_id_o   = hold_id_r  ;
    assign left_shift_data_o = hold_data_r;
    assign left_shift_flag_o = not_empty_flag_r;

    assign right_shift_id_o   = hold_id_r  ;
    assign right_shift_data_o = hold_data_r;
    assign right_shift_flag_o = not_empty_flag_r;

endmodule