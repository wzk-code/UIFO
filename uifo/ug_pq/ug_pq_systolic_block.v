//*************************************************************************** 
//   Copyright(c)2025, Xidian University D405. 
//   All rights reserved 
// 
//   IP Name         :   Null 
//   File name       :   ug_pq_systolic_block.v 
//   Module name     :   ug_pq_systolic_block 
//   Author          :   Wang Zekun 
//   Date            :   2026/04/24
//   Version         :   v1.5
//   Verison History :   v1.0/v1.1/v1.2/v1.3/v1.4/v1.5
//   Edited by       :   Wang Zekun 
//   Modification history : v1.0 Initial revision 
//                          v1.1 because of 4_6_2 bug, rethink between_flag
//                          v1.2 modify compare_data_flag
//                          v1.3 modify for piuo
//                          v1.4 modify empty_flag
//                          v1.5 same rank do not move
// ---------------------------------------------------------------------------- 
// Abstract : systolic block with shift block
//            based rtl5
//            only modify empty_flag same with ugpifo
//
//----------------------------------------------------------------------------- 
// Programmer's model 
// 
//----------------------------------------------------------------------------- 
//interface list : 
//        
//`define Error_Detect
module ug_pq_systolic_block #(
    parameter ID_WIDTH = 4,
    parameter VALUE_WIDTH = 8,
    parameter shift_block_M = 6
) (
    input   wire                            clk,
    input   wire                            rst_n,
    
    //==============================================================================
    input   wire                            push_valid_i,
    input   wire    [ID_WIDTH-1:0]          push_id_i,
    input   wire    [VALUE_WIDTH-1:0]       push_data_i,
    input   wire                            push_first_valid_i,

    input   wire    [ID_WIDTH-1:0]          delete_id_i,
    input   wire                            delete_valid_i,

    input   wire                            pop_valid_i,

    input   wire                            overflow_en_i,
    
    //==============================================================================
    output  wire                            push_valid_o,
    output  wire    [ID_WIDTH-1:0]          push_id_o,
    output  wire    [VALUE_WIDTH-1:0]       push_data_o,
    output  wire                            push_first_valid_o,

    output  wire    [ID_WIDTH-1:0]          delete_id_o,
    output  wire                            delete_valid_o,

    output  wire                            pop_valid_o,

    output  reg                             overflow_en_o,

    //==============================================================================
    input   wire    [ID_WIDTH-1:0]          next_first_id_i,
    input   wire    [VALUE_WIDTH-1:0]       next_first_data_i,
    input   wire                            next_first_flag_i,

    output  wire    [ID_WIDTH-1:0]          first_id_o,
    output  wire    [VALUE_WIDTH-1:0]       first_data_o,
    output  wire                            first_flag_o

);
    wire   [ID_WIDTH-1:0]          left_shift_id_i      [0:shift_block_M-1];
    wire   [VALUE_WIDTH-1:0]       left_shift_data_i    [0:shift_block_M-1];
    wire                           left_shift_flag_i    [0:shift_block_M-1];
    
    wire   [ID_WIDTH-1:0]          right_shift_id_i     [0:shift_block_M-1];
    wire   [VALUE_WIDTH-1:0]       right_shift_data_i   [0:shift_block_M-1];
    wire                           right_shift_flag_i   [0:shift_block_M-1];
    

    wire   [ID_WIDTH-1:0]          left_shift_id_o      [0:shift_block_M-1];
    wire   [VALUE_WIDTH-1:0]       left_shift_data_o    [0:shift_block_M-1];
    wire                           left_shift_flag_o    [0:shift_block_M-1];

    wire   [ID_WIDTH-1:0]          right_shift_id_o     [0:shift_block_M-1];
    wire   [VALUE_WIDTH-1:0]       right_shift_data_o   [0:shift_block_M-1];
    wire                           right_shift_flag_o   [0:shift_block_M-1];

    wire                                        delete_find_id;
    wire   [shift_block_M-1:0]                  delete_id_flag;
    wire   [shift_block_M-1:0]                  delete_id_flag_minus;
    wire   [shift_block_M-1:0]                  delete_id_flag_lz;

    wire   [shift_block_M-1:0]                  compare_id_flag;
    wire   [shift_block_M-1:0]                  compare_id_flag_minus;

    wire   [shift_block_M-1:0]                  same_position_flag;

    wire   [shift_block_M:0]                    compare_data_flag;
    wire   [shift_block_M:0]                    compare_data_flag_lp;
    wire   [shift_block_M:0]                    compare_data_flag_minus;
    wire   [shift_block_M:0]                    compare_data_flag_lp_minus;

    wire                                find_id;
    wire                                find_value;

    reg                                 delete_valid_r;
    reg     [ID_WIDTH-1:0]              delete_id_r;
    reg                                 pop_valid_r   ;
    //reg                                 first_en_r   ;

    reg                                 push_first_valid_r;
    reg                                 push_valid_i_r1;
    reg     [ID_WIDTH-1:0]              push_id_i_r1;
    reg     [VALUE_WIDTH-1:0]           push_data_i_r1;
    
    always @(posedge clk or negedge rst_n) begin
        if (~rst_n) begin
            delete_valid_r          <= 1'b0;
            delete_id_r             <= {ID_WIDTH{1'b0}};
            pop_valid_r             <= 1'b0;

            push_valid_i_r1         <= 1'b0;
            push_id_i_r1            <= {ID_WIDTH{1'b0}};
            push_data_i_r1          <= {VALUE_WIDTH{1'b0}};
            push_first_valid_r      <= 1'b0;
        end
        else begin
            delete_valid_r          <= delete_valid_i;
            delete_id_r             <= delete_id_i;
            pop_valid_r             <= pop_valid_i;

            push_valid_i_r1         <= push_valid_i  & (~(|same_position_flag));
            push_id_i_r1            <= push_id_i     ;
            push_data_i_r1          <= push_data_i   ;
            push_first_valid_r      <= push_first_valid_i;
        end
    end
    
    always @(posedge clk or negedge rst_n) begin
        if (~rst_n) begin
            overflow_en_o           <= 1'b0;
        end
        else begin
            overflow_en_o           <= overflow_en_i;
        end
    end

    wire   [shift_block_M-1:0]                  left_shift_push_en;
    wire   [shift_block_M-1:0]                  left_shift_delete_en;
    wire   [shift_block_M-1:0]                  left_shift_pop_en;

    reg    [shift_block_M-1:0]                  set_en_r;
    wire   [shift_block_M-1:0]                  set_en_true;
    wire   [ID_WIDTH-1:0]                       set_id;
    wire   [VALUE_WIDTH-1:0]                    set_data;
    
    wire                                        id_match_data_no ;
    wire                                        id_no_data_match ;
    wire                                        id_no_data_no    ;
    
    wire                                        id_match_data_yes_left;
    wire                                        id_match_data_yes_right;

    wire   [shift_block_M-1:0]                  right_shift_push_en;
    
    reg    [shift_block_M-1:0]                  right_shift_en_r;
    reg    [shift_block_M-1:0]                  left_shift_en_r ;

    reg                                         between_lf_flag_r;

    reg                                         push_first_valid_o_r;
    reg                                         find_value_r;
    reg                                         find_id_r;
    reg                                         delete_find_id_r;

    wire    [ID_WIDTH-1:0]                      temp_id_right;
    wire    [VALUE_WIDTH-1:0]                   temp_data_right;
    wire                                        pp_conflict;

    wire                                        continue_pop_pop;

    assign pp_conflict = pop_valid_i & (push_valid_i | push_first_valid_i);

    always @(posedge clk or negedge rst_n) begin
        if (~rst_n) begin
            between_lf_flag_r   <= 'b0;
            //continue_pop_pop_r  <= 'b0;
        end
        else begin
            between_lf_flag_r   <= compare_data_flag[shift_block_M];
            //continue_pop_pop_r  <= continue_pop_pop;
        end
    end

    //===================================================================================
    //cycle 1
    assign delete_find_id = (|delete_id_flag);

    assign find_id = (|compare_id_flag);
    
    assign find_value = (|compare_data_flag[shift_block_M-1:0]);

    wire not_empty_flag;
    wire xor_flag;
    wire cmp_result;

    assign not_empty_flag = next_first_flag_i;

    assign xor_flag = push_data_i[VALUE_WIDTH-1] ^ next_first_data_i[VALUE_WIDTH-1];

    assign cmp_result = xor_flag 
                        ? (overflow_en_i ~^ push_data_i[VALUE_WIDTH-1])
                        : (push_data_i[VALUE_WIDTH-2:0] < next_first_data_i[VALUE_WIDTH-2:0]);// & (pop_valid_i |id_match_data_no);//right shift, left_shift_en valid

    //assign cmp_result = (push_data_i[VALUE_WIDTH-1:0] < next_first_data_i[VALUE_WIDTH-1:0]);// & (pop_valid_i |id_match_data_no);//right shift, left_shift_en valid

    assign compare_data_flag[shift_block_M] = not_empty_flag ? cmp_result & push_valid_i : push_valid_i;
    
    always @(posedge clk or negedge rst_n) begin
        if (~rst_n) begin
            find_value_r  <= 1'b0;
            find_id_r     <= 1'b0;
            delete_find_id_r <= 1'b0;
        end
        else begin
            find_value_r  <= find_value;
            find_id_r     <= find_id;
            delete_find_id_r <= delete_find_id;
        end
    end

    //===================================================================================

    assign id_match_data_no  = (~(|same_position_flag)) & find_id & ~find_value;//right shift, left_shift_en valid

    assign id_no_data_match  = ~find_id & find_value;//left shift, right_shift_en valid

    assign id_no_data_no     = ~find_id & ~find_value;//push to next

    //need to consider id match and Value match
    //          left shift     
    //id_flag     0 0 1 0 0 0 0 0
    //data_flag 1 1 1 1 1 1 1 0 0
    //set_r       0 0 0 0 0 1 0 0
    //left_in     0 0 0 0 0 0 0 0
    //right_in    0 0 1 1 1 0 0 0
    assign id_match_data_yes_left = find_id & find_value & |(compare_id_flag & compare_data_flag[shift_block_M-1:0]);//left shift, right_shift_en valid

    //          right shift
    //id_flag     0 0 0 0 0 0 1 0
    //data_flag 1 1 1 0 0 0 0 0 0
    //set_r       0 0 1 0 0 0 0 0
    //left_in     0 0 0 1 1 1 1 0
    //right_in    0 0 0 0 0 0 0 0
    assign id_match_data_yes_right = (~(|same_position_flag)) & find_id & (find_value | compare_data_flag[shift_block_M]) & ~(|(compare_id_flag & compare_data_flag[shift_block_M-1:0]));//right shift, left_shift_en valid

    //===================================================================================
    // boolean operation
    assign delete_id_flag_minus = delete_id_flag - 1'b1;
    assign delete_id_flag_lz    = delete_id_flag - 1'b1 + delete_id_flag;

    // boolean operation
    assign compare_id_flag_minus = compare_id_flag - 1'b1;

    assign compare_data_flag_lp =  compare_data_flag[shift_block_M:1];

    assign compare_data_flag_lp_minus =  compare_data_flag_lp - 1'b1;

    assign compare_data_flag_minus = compare_data_flag - 1'b1;

    //===================================================================================

    wire    [shift_block_M-1:0]     push_first_set_en;
    wire    [shift_block_M-1:0]     right_push_first_en;

    assign push_first_set_en = {{(shift_block_M-1){1'b0}},1'b1};
    assign right_push_first_en = ~push_first_set_en;
    
    assign right_shift_push_en = {compare_data_flag ~^ compare_id_flag_minus,1'b0};

    //cycle 2
    always @(posedge clk or negedge rst_n) begin
        if (~rst_n) begin
            right_shift_en_r <= 'b0;
        end
        else if(push_first_valid_i)begin
            right_shift_en_r <= right_push_first_en & delete_id_flag_lz;
        end
        else if((id_match_data_yes_left | id_no_data_match) & ~pop_valid_i)begin
            right_shift_en_r <= right_shift_push_en;
        end
        else if(pop_valid_i & (find_value | compare_data_flag[shift_block_M]) | id_match_data_yes_right)begin
            right_shift_en_r <= 'b0;
        end
        else begin
            right_shift_en_r <= 'b0;
        end
    end

    //===================================================================================
    assign left_shift_push_en = ~(compare_id_flag_minus + compare_data_flag);//compare_data_flag_lp ~^ compare_id_flag_minus;

    //delete means right shift
    assign left_shift_delete_en = ~delete_id_flag_minus;

    //===================================================================================
    //pop means right shift
    assign left_shift_pop_en = {shift_block_M{1'b1}};
    
    always @(posedge clk or negedge rst_n) begin
        if (~rst_n) begin
            left_shift_en_r  <= 'b0;
        end
        else if(push_first_valid_i)begin
            left_shift_en_r  <= 'b0;
        end
        else if(id_match_data_yes_right | id_match_data_no)begin
            left_shift_en_r  <= left_shift_push_en;
        end
        else if(pop_valid_i & (find_value | compare_data_flag[shift_block_M]))begin
            left_shift_en_r  <=  ~compare_data_flag_lp;
        end
        else if(pop_valid_i & ~(|compare_data_flag))begin
            left_shift_en_r  <=  left_shift_pop_en;
        end
        else begin
            left_shift_en_r  <= left_shift_delete_en;
        end
    end

    //===================================================================================
    //set position

    always @(posedge clk or negedge rst_n) begin
        if (~rst_n) begin
            set_en_r <= 'b0;
        end
        // push first, can not set by compare_data_flag
        else if (push_first_valid_i) begin
            set_en_r <= push_first_set_en;
        end
        // id_match_data_yes_right
        else if (id_match_data_yes_right | (pp_conflict & (find_value | compare_data_flag[shift_block_M])))begin
            set_en_r <= ~compare_data_flag_minus[shift_block_M:1];
        end
        // id_match_data_yes_left or new node
        else if (id_no_data_match | id_match_data_yes_left)begin
            set_en_r <= ~compare_data_flag_minus[shift_block_M-1:0];
        end
        else begin
            set_en_r <= 'b0;
        end
    end

    // if push and pop conflict
    assign set_en_true = set_en_r;
    assign set_id      = push_id_i_r1  ;
    assign set_data    = push_data_i_r1;

    //=============================================================================
    //========================next PE interface====================
    //=============================================================================

    reg                            push_valid_o_r;
    reg    [ID_WIDTH-1:0]          push_id_o_r;
    reg    [VALUE_WIDTH-1:0]       push_data_o_r;

    reg                            delete_valid_o_r;
    reg    [ID_WIDTH-1:0]          delete_id_o_r;

    //only left shift en[last],can pop PE
    reg                            pop_valid_o_r1;
    
    always @(posedge clk or negedge rst_n) begin
        if (~rst_n) begin
            pop_valid_o_r1 <= 'b0;
            
        end
        else begin
            pop_valid_o_r1 <= left_shift_en_r[shift_block_M-1] & ~set_en_true[shift_block_M-1];
        end
    end

    //assign pop_valid_o = push_valid_i_r1 ? pop_valid_o_r1 : pop_valid_r;
    assign pop_valid_o = pop_valid_o_r1 ;

    // When the current element changes, the previous-level temp element needs to be notified
    // flash parent PE
    assign first_id_o       =  set_en_r[0] ? set_id   : (left_shift_en_r[0] ? right_shift_id_o[1] : right_shift_id_o[0]);
    assign first_data_o     =  set_en_r[0] ? set_data : (left_shift_en_r[0] ? right_shift_data_o[1] : right_shift_data_o[0]);
    assign first_flag_o     =  set_en_r[0] ? 1'b1     : (left_shift_en_r[0] ? right_shift_flag_o[1] : right_shift_flag_o[0]);

    // push operation
    always @(posedge clk or negedge rst_n) begin
        if (~rst_n) begin
            push_valid_o_r          <= 1'b0;
            push_id_o_r             <= {ID_WIDTH{1'b0}};
            push_data_o_r           <= {VALUE_WIDTH{1'b1}};
            push_first_valid_o_r    <= 1'b0    ;
        end
        else if (push_valid_i_r1 & ~find_value_r & ~((pop_valid_r | find_id_r) & between_lf_flag_r) & ~set_en_true[shift_block_M-1]) begin
            push_valid_o_r          <= push_valid_i_r1;
            push_id_o_r             <= push_id_i_r1  ;
            push_data_o_r           <= push_data_i_r1;
            push_first_valid_o_r    <= 1'b0;
        end
        //current PE last element changed, need to push to next PE, cannot set & left at same time
        else if (// right in,// set in last element
            ((right_shift_en_r[shift_block_M-1] | set_en_true[shift_block_M-1]) & ~find_id_r & ~pop_valid_r) & (right_shift_flag_o[shift_block_M-1]) & ~(delete_find_id_r)) begin
            push_valid_o_r          <= 1'b0;
            push_id_o_r             <= temp_id_right;
            push_data_o_r           <= temp_data_right;
            push_first_valid_o_r    <= (push_valid_i_r1 | push_first_valid_r);
        end
        else begin
            push_valid_o_r          <= 1'b0;
            push_id_o_r             <= {ID_WIDTH{1'b0}};
            push_data_o_r           <= {VALUE_WIDTH{1'b1}};
            push_first_valid_o_r    <= 1'b0    ;
        end
    end
    
    assign push_valid_o = push_valid_o_r;
    assign push_id_o    = push_id_o_r;
    assign push_data_o  = push_data_o_r;
    assign push_first_valid_o = push_first_valid_o_r;

    // delete operation
    always @(posedge clk or negedge rst_n) begin
        if (~rst_n) begin
            delete_valid_o_r  <= 1'b0;
            delete_id_o_r     <= {ID_WIDTH{1'b0}};
        end
        // delete, and id not found
        else if (~delete_find_id_r & delete_valid_r) begin
            delete_valid_o_r  <= delete_valid_r;
            delete_id_o_r     <= delete_id_r;
        end 
        // push, and value found but id not found, need to find id in other's PE and delete
        else if (~find_id_r & find_value_r & push_valid_i_r1) begin
            delete_valid_o_r  <= push_valid_i_r1;
            delete_id_o_r     <= push_id_i_r1;
        end
        else begin
            delete_valid_o_r  <= 1'b0;
            delete_id_o_r     <= {ID_WIDTH{1'b0}};
        end
    end

    assign delete_valid_o = delete_valid_o_r;
    assign delete_id_o    = delete_id_o_r;

    //=============================================================================
    //============================ shift_block connection =========================
    //=============================================================================

    genvar i;
    generate
        for(i = 0; i <shift_block_M; i=i+1) begin:u_shift_block

            ug_pq_shift_block5 #(
                .ID_WIDTH       (ID_WIDTH   ),
                .VALUE_WIDTH    (VALUE_WIDTH)   
                )
                u_shift_block(
                .clk                    (clk),
                .rst_n                  (rst_n),

                .push_valid_i           (~push_first_valid_i & push_valid_i),
                .push_id_i              (push_id_i),
                .push_data_i            (push_data_i),

                .delete_valid_i         (delete_valid_i),
                .delete_id_i            (delete_id_i),

                .overflow_en_i          (overflow_en_i),

                .set_i                  (set_en_true[i]),
                .set_id_i               (set_id  ),
                .set_data_i             (set_data),

                .left_shift_en_i        (left_shift_en_r[i]),
                .right_shift_en_i       (right_shift_en_r[i]),

                .left_shift_id_i        (left_shift_id_i[i]),
                .left_shift_data_i      (left_shift_data_i[i]),
                .left_shift_flag_i      (left_shift_flag_i[i]),

                .left_shift_id_o        (left_shift_id_o[i]),
                .left_shift_data_o      (left_shift_data_o[i]),
                .left_shift_flag_o      (left_shift_flag_o[i]),

                .right_shift_id_i       (right_shift_id_i[i]),
                .right_shift_data_i     (right_shift_data_i[i]),
                .right_shift_flag_i     (right_shift_flag_i[i]),

                .right_shift_id_o       (right_shift_id_o[i]),
                .right_shift_data_o     (right_shift_data_o[i]),
                .right_shift_flag_o     (right_shift_flag_o[i]),

                .push_id_flag_o         (compare_id_flag[i]),
                .push_data_flag_o       (compare_data_flag[i]),
                .same_position_flag_o   (same_position_flag[i]),
                .delete_id_flag_o       (delete_id_flag[i])
            );

            if(i == shift_block_M-1) begin
                assign left_shift_id_i[shift_block_M-1]       = next_first_id_i;
                assign left_shift_data_i[shift_block_M-1]     = next_first_data_i;
                assign left_shift_flag_i[shift_block_M-1]     = next_first_flag_i;

                assign right_shift_id_i[shift_block_M-1]      = right_shift_id_o[shift_block_M-2];
                assign right_shift_data_i[shift_block_M-1]    = right_shift_data_o[shift_block_M-2];
                assign right_shift_flag_i[shift_block_M-1]    = right_shift_flag_o[shift_block_M-2];
            end
            else if (i == 0) begin
                assign left_shift_id_i[0]    = right_shift_id_o[1];
                assign left_shift_data_i[0]  = right_shift_data_o[1];
                assign left_shift_flag_i[0]  = right_shift_flag_o[1];

                assign right_shift_id_i[0]   = push_id_i;
                assign right_shift_data_i[0] = push_data_i;
                assign right_shift_flag_i[0] = push_valid_i | push_first_valid_i; 

                `ifdef Error_Detect
                always @(*) begin
                    if(right_shift_id_o[0] == right_shift_id_o[1] && right_shift_id_o[0] != 0) begin
                        $display("---------------ERROR");
                        $display("---------------ERROR");
                        $display("---------------ERROR");
                        $display("---------------ERROR");
                        $display("---------------right_shift_id_o error at %m,%03t ns\n", $time);
                        # (10);
                        $stop;
                    end 
                end
                always @(*) begin
                    if(right_shift_data_o[0][VALUE_WIDTH-2:0] > right_shift_data_o[1][VALUE_WIDTH-2:0] 
                        && (right_shift_data_o[0][VALUE_WIDTH-1] ~^ right_shift_data_o[1][VALUE_WIDTH-1])) begin
                        $display("---------------ERROR");
                        $display("---------------ERROR");
                        $display("---------------ERROR");
                        $display("---------------ERROR");
                        $display("---------------right_shift_data_o error at %m,%03t ns\n", $time);
                        # (10);
                        $stop;
                    end 
                end
                `endif

            end
            else begin
                assign left_shift_id_i[i]       = right_shift_id_o[i+1];
                assign left_shift_data_i[i]     = right_shift_data_o[i+1];
                assign left_shift_flag_i[i]     = right_shift_flag_o[i+1];

                assign right_shift_id_i[i]      = left_shift_id_o[i-1];
                assign right_shift_data_i[i]    = left_shift_data_o[i-1];
                assign right_shift_flag_i[i]    = left_shift_flag_o[i-1];

                `ifdef Error_Detect
                always @(*) begin
                    if(right_shift_id_o[i] == right_shift_id_o[i+1] && right_shift_id_o[i] != 0) begin
                        $display("---------------ERROR");
                        $display("---------------ERROR");
                        $display("---------------ERROR");
                        $display("---------------ERROR");
                        $display("---------------right_shift_id_o error at %m,%03t ns\n", $time);
                        # (10);
                        $stop;
                    end 
                end
                always @(*) begin
                    if(right_shift_data_o[i][VALUE_WIDTH-2:0] > right_shift_data_o[i+1][VALUE_WIDTH-2:0] 
                        && (right_shift_data_o[i][VALUE_WIDTH-1] ~^ right_shift_data_o[i+1][VALUE_WIDTH-1])) begin
                        $display("---------------ERROR");
                        $display("---------------ERROR");
                        $display("---------------ERROR");
                        $display("---------------ERROR");
                        $display("---------------right_shift_data_o error at %m,%03t ns\n", $time);
                        # (10);
                        $stop;
                    end 
                end
                `endif
            end
        end
    endgenerate
    
    assign temp_id_right                          = left_shift_id_o[shift_block_M-1];
    assign temp_data_right                        = left_shift_data_o[shift_block_M-1];
  
    `ifdef Error_Detect
    always @(posedge clk) begin
        if((set_en_r & (set_en_r - 1)) != 0) begin
            $display("---------------ERROR");
            $display("---------------ERROR");
            $display("---------------ERROR");
            $display("---------------ERROR");
            $display("---------------set_en_r error at %m,%03t ns\n", $time);
            # (10);
            $stop;
        end
    end
    `endif
    
endmodule
