//*************************************************************************** 
//   Copyright(c)2025, Xidian University D405. 
//   All rights reserved 
// 
//   IP Name         :   Null 
//   File name       :   uifo_top_tb.sv 
//   Module name     :   uifo_top_tb 
//   Author          :   Wang Zekun 
//   Date            :   2025/12/23
//   Version         :   v1.0
//   Verison History :   v1.0
//   Edited by       :   Wang Zekun 
//   Modification history : v1.0 Initial revision 
//                          
// ---------------------------------------------------------------------------- 
// Abstract : test PIUO3
//
//----------------------------------------------------------------------------- 
// Programmer's model 
// 
//----------------------------------------------------------------------------- 
//interface list : 
//        seed 410240768
module uifo_top_tb;

  //##################################################################################
  //====================================parameter======================================
  //##################################################################################

  // Parameters
    parameter TIME_CYCLE           = 2;

    parameter NUM_of_class            = 16  ;
    parameter NUM_of_class_priority   = 4096  ;
    parameter NUM_of_element          = 256 ;
    parameter NUM_of_element_priority = 16  ;//Parameter must be a multiple of 4.

    localparam CLASS_ID_W             = $clog2(NUM_of_class);
    localparam CLASS_PRIORITY_W       = $clog2(NUM_of_class_priority);
    
    localparam ELEME_ID_W             = $clog2(NUM_of_element);
    localparam ELEME_PRIORITY_W       = $clog2(NUM_of_element_priority);
    
    parameter bitmap_width            = 4;
    parameter Tree_WIDTH              = $clog2(bitmap_width); //bitmap = 2**Tree_WIDTH; Forbiden modify, Dont Touch  !!!!!!!!!!!

    parameter UG_PIFO_shift_block_M  = 4;
    parameter UG_PIFO_PE_NUM         = ( (1 << CLASS_ID_W) + UG_PIFO_shift_block_M - 1 ) / UG_PIFO_shift_block_M;

    parameter RANDOM_TEST            = 0;
    parameter RANDOM_TEST_2          = 0;
    parameter RANDOM_COUNT           = 80;
    parameter ONE_BY_ONE             = 1;

  //##################################################################################
  //====================================clock & reset======================================
  //##################################################################################

    logic                           clk;
    logic                           rst_n;
    initial begin
      if(NUM_of_element_priority % Tree_WIDTH != 0) begin
        $display("#############################################");
        $display("############## Configure Error ##############");
        $display("#############################################");
        $stop;
      end
        clk   = 1'b0;
        rst_n = 1'b0;
        # (1*TIME_CYCLE);
        rst_n = 1'b1;
    end

    always begin
       #(TIME_CYCLE/2)  clk <= ~clk ;
    end

  //##################################################################################
  //====================================function signals======================================
  //##################################################################################

    logic   [CLASS_ID_W-1:0]          enqueue_class_id_i    ;
    logic   [CLASS_PRIORITY_W-1:0]    enqueue_class_rank_i  ;
    logic   [ELEME_ID_W-1:0]          enqueue_ele_id_i    ;
    logic   [ELEME_PRIORITY_W-1:0]    enqueue_ele_rank_i  ;
    logic                             enqueue_valid_i     ;
    logic                             dequeue_valid_i      ;

    logic   [CLASS_ID_W-1:0]          dequeue_class_id_o    ;
    logic   [CLASS_PRIORITY_W-1:0]    dequeue_class_rank_o  ;
    logic   [ELEME_ID_W-1:0]          dequeue_ele_id_o    ;
    logic   [ELEME_PRIORITY_W-1:0]    dequeue_ele_rank_o  ;
    logic                             dequeue_valid_o     ;

    logic                           operation_rdy      ;
    logic                           queue_full      ;
    logic                           queue_empty      ;
    int                             enqueue_count      ;
    int                             dequeue_count       ;
    
    class Transaction;
      rand bit [CLASS_ID_W-1:0]             rand_class_id;
      rand bit [CLASS_PRIORITY_W-1:0]       rand_class_rank;
      rand bit [ELEME_ID_W-1:0]             rand_element_id;
      rand bit [ELEME_PRIORITY_W-1:0]       rand_element_rank;

      //constraint c_id_equal {
      //  rand_element_id == rand_class_id;
      //}
    endclass


    Transaction tx;

    int value_by_id[int];
    int sorted_keys[$];

    // 定义键值对结构体
    typedef struct {int key; int value;} Pair;
    Pair pairs[$];

    int seed;

    logic [2:0] delay;
    int enq_num;
    int deq_num;
    int force_deq_num;
  //##################################################################################
  //====================================procedure======================================
  //##################################################################################

    int time_count;
    int enqueue_model_file = $fopen("enqueue_output.txt", "w");
    int dequeue_model_file  = $fopen("dequeue_output.txt", "w");
      
    initial begin
  
        if (enqueue_model_file == 0) begin
            $display("Error: Could not open file enqueue_output.txt!");
            $finish;
        end

        enqueue_count    = 0;
        dequeue_count     = 0;

        //===============================================================================
        enqueue_class_id_i     = {CLASS_ID_W{1'b0}};
        enqueue_class_rank_i   = {CLASS_PRIORITY_W{1'b0}};
        enqueue_ele_id_i       = {ELEME_ID_W{1'b0}};
        enqueue_ele_rank_i     = {ELEME_PRIORITY_W{1'b0}};
        enqueue_valid_i        = 1'b0;
        dequeue_valid_i        = 1'b0;

        tx = new();

        $display("===================================================================");
        $display("===================================================================");

        # (6*TIME_CYCLE);
        if(RANDOM_TEST == 1) begin
          $display("================================= RANDOM_TEST =================================");
          //$stop;

          repeat(RANDOM_COUNT) begin
            repeat(UG_PIFO_shift_block_M * UG_PIFO_PE_NUM) begin

              // 一直等到真正允许入队
              while (1) begin
                @(posedge clk);

                if (operation_rdy && (queue_full == 1'b0)) begin
                  break;
                end
                if (queue_full == 1'b1) begin
                  $display("---------------Bucket Full %05t ns---------------\n", $time);

                  tx.randomize();

                  repeat(tx.rand_element_id) begin
                    dequeue_task();
                  end

                  delay = tx.rand_element_id;
                  #(delay * TIME_CYCLE);

                  repeat(tx.rand_element_id) begin
                    dequeue_task();
                  end
                end
              end

              // 入队前再做一次硬检查
              if (!(operation_rdy && (queue_full == 1'b0))) begin
                $fatal("enqueue condition failed: operation_rdy=%0b queue_full=%0b time=%0t",
                      operation_rdy, queue_full, $time);
              end

              tx.randomize();
              enqueue_task(tx.rand_class_id,tx.rand_class_rank,tx.rand_element_id,tx.rand_element_rank);

            end
          end
        end
        else if (RANDOM_TEST_2 == 1) begin
          $display("================================= RANDOM_TEST_2 =================================");
          //$stop;
          repeat (RANDOM_COUNT) begin

            tx.randomize();
            enq_num = tx.rand_element_id;

            repeat (enq_num) begin
              safe_enqueue_once();
            end

            tx.randomize();
            deq_num = tx.rand_element_id;

            repeat (deq_num) begin
              dequeue_task();
            end

          end
        end
        else if(ONE_BY_ONE == 1) begin
          $display("================================= ONE_BY_ONE =================================");
          //$stop;
          repeat(RANDOM_COUNT) begin
            tx.randomize();
            enqueue_task(tx.rand_class_id,tx.rand_class_rank,tx.rand_element_id,tx.rand_element_rank);
            dequeue_task(); 
          end
        end
        else begin
          $display("================================= NORMAL =================================");
          repeat (0) begin
            tx.randomize();
            enqueue_task(tx.rand_class_id,tx.rand_class_rank,tx.rand_element_id,tx.rand_element_rank);
          end
          enqueue_task(8'h0,8'h0,16'h0000,16'h0);
          dequeue_task();
          enqueue_task(8'h1,8'h0,16'h0100,16'h0);
          dequeue_task();

          enqueue_task(8'h2,8'h0,16'h0200,16'h0);
          enqueue_task(8'h3,8'h0,16'h0300,16'h0);

          enqueue_task(8'h0,8'h0,16'h0001,16'h0);
          enqueue_task(8'h1,8'h0,16'h0101,16'h0);
          enqueue_task(8'h2,8'h0,16'h0201,16'h0);
          dequeue_task();

          enqueue_task(8'h3,8'h0,16'h0301,16'h0);
          enqueue_task(8'h4,8'h0,16'h0400,16'h0);
          
          enqueue_task(8'h0,8'h0,16'h0002,16'h0);
          enqueue_task(8'h1,8'h0,16'h0102,16'h0);
          enqueue_task(8'h2,8'h0,16'h0202,16'h0);
          dequeue_task();
          enqueue_task(8'h3,8'h0,16'h0302,16'h0);

          enqueue_task(8'h0,8'h0,16'h0003,16'h0);
          enqueue_task(8'h1,8'h0,16'h0103,16'h0);
          dequeue_task();
          enqueue_task(8'h2,8'h0,16'h0203,16'h0);
          enqueue_task(8'h3,8'h0,16'h0303,16'h0);

          enqueue_task(8'h0,8'h0,16'h0004,16'h0);
          enqueue_task(8'h1,8'h0,16'h0104,16'h0);
          dequeue_task();

          enqueue_task(8'h3,8'h0,16'h0304,16'h0);
          dequeue_task();

          enqueue_task(8'h2,8'h0,16'h0204,16'h0);
          dequeue_task();

          repeat(10)
            dequeue_task();



/*          
          time_count = 0;
          while (queue_full == 1'b0) begin
            tx.randomize();
            enqueue_task(tx.rand_class_id,tx.rand_class_rank,{tx.rand_element_id + time_count},tx.rand_element_rank);
            time_count = time_count + 1;
          end

          while (queue_empty == 1'b0) begin
            dequeue_task();
          end
*/

          //while (1) begin
          //  dequeue_task();
          //  if(uifo_top_tb.u_uifo_top3.u_ug_pq.u_systolic_block[0].u_systolic_block.right_shift_flag_o[0] == 1'b0)
          //    break;
          //end
        end


        while (1) begin
          if(uifo_top_tb.u_uifo_top3.u_ug_pq.u_systolic_block[0].u_systolic_block.right_shift_flag_o[0] == 1'b0)
            break;
          else
            dequeue_task();
        end

        # (UG_PIFO_shift_block_M*UG_PIFO_PE_NUM*TIME_CYCLE*2);
        $display("---------------all enqueue number is %0d---------------", enqueue_count);
        $display("---------------all dequeue number is %0d---------------", dequeue_count);

        if(RANDOM_TEST == 1)
          $display("---------------test model is [RANDOM TEST]---------------");
        else if(ONE_BY_ONE == 1)
          $display("---------------test model is [ONE BY ONE]---------------");
        else
          $display("---------------test model is [Self Define]---------------");

        $display("---------------stop time: %03t---------------", $time);

        $fclose(enqueue_model_file);
        $fclose(dequeue_model_file);

        seed = $get_initial_random_seed();
        $display("Initial random seed = %0d (0x%0h)", seed, seed);
        $stop;

    end
  task automatic safe_enqueue_once();
    tx.randomize();

    while (1) begin
      @(posedge clk);

      if (queue_full == 1'b1) begin
        $display("---------------Queue Full %05t ns, force dequeue---------------", $time);

        tx.randomize();
        force_deq_num = tx.rand_element_id;

        repeat (force_deq_num) begin
          dequeue_task();
        end

        continue;
      end

      if (operation_rdy && (queue_full == 1'b0)) begin
        enqueue_task_1(
          tx.rand_class_id,
          tx.rand_class_rank,
          tx.rand_element_id,
          tx.rand_element_rank
        );
        break;
      end
    end
  endtask
  //##################################################################################
  //====================================instance======================================
  //##################################################################################

  uifo_top3 # (
    .NUM_of_element               (NUM_of_element),
    .NUM_of_element_priority      (NUM_of_element_priority),
    .NUM_of_class                 (NUM_of_class),
    .NUM_of_class_priority        (NUM_of_class_priority),

    .CLASS_ID_W                   (CLASS_ID_W),
    .CLASS_PRIORITY_W             (CLASS_PRIORITY_W),

    .ELEME_ID_W                   (ELEME_ID_W),
    .ELEME_PRIORITY_W             (ELEME_PRIORITY_W),

    .Tree_WIDTH                   (Tree_WIDTH),

    .UG_PIFO_PE_NUM               (UG_PIFO_PE_NUM),
    .UG_PIFO_shift_block_M        (UG_PIFO_shift_block_M)
  )
  u_uifo_top3 (
    .clk                            (clk),
    .rst_n                          (rst_n),

    //======================================================
    //.enqueue_valid_0_i              (enqueue_valid_i),

    .update_class_valid_0_i         (enqueue_valid_i),
    .update_class_id_0_i            (enqueue_class_id_i),
    .update_class_rank_0_i          (enqueue_class_rank_i),

    .enqueue_ele_valid_0_i          (enqueue_valid_i),
    .enqueue_ele_id_0_i             (enqueue_ele_id_i),
    .enqueue_ele_rank_0_i           (enqueue_ele_rank_i),

    //======================================================
    //.dequeue_valid_0_i              (1'b0),
    .dequeue_valid_0_i              (dequeue_valid_i),

    //======================================================
    .dequeue_valid_0_o              (dequeue_valid_o),
    .dequeue_class_id_0_o           (dequeue_class_id_o),
    .dequeue_ele_id_0_o             (dequeue_ele_id_o),
    //.dequeue_ele_rank_0_o           (dequeue_ele_rank_o),

    .operation_rdy_o                (operation_rdy),
    .queue_full_o                   (queue_full),
    .queue_empty_o                  (queue_empty),

    .piuo_overflow_en_0_i           (1'b0)
  );

  //##############################################################################
  //===================================task=======================================
  //##############################################################################

  task enqueue_task;
    input logic  [CLASS_ID_W-1:0]              class_id_i;
    input logic  [CLASS_PRIORITY_W-1:0]        class_rank_i;
    input logic  [ELEME_ID_W-1:0]              element_id_i;
    input logic  [ELEME_PRIORITY_W-1:0]        element_rank_i;

    @(posedge clk);
    wait(operation_rdy == 1'b1);
    dequeue_valid_i         = 1'b0;

    enqueue_valid_i        = 1'b1;
    enqueue_class_id_i     = class_id_i;
    enqueue_class_rank_i   = class_rank_i;
    enqueue_ele_id_i       = element_id_i;
    enqueue_ele_rank_i     = element_rank_i;

    @(posedge clk);
    enqueue_valid_i        = 1'b0;
    dequeue_valid_i         = 1'b0;
    enqueue_class_id_i     = {CLASS_ID_W{1'b0}};
    enqueue_class_rank_i   = {CLASS_PRIORITY_W{1'b0}};
    enqueue_ele_id_i       = {ELEME_ID_W{1'b0}};
    enqueue_ele_rank_i     = {ELEME_PRIORITY_W{1'b0}};
    
  endtask
/**/
task automatic enqueue_task_1(
  input logic [CLASS_ID_W-1:0] class_id,
  input logic [CLASS_PRIORITY_W-1:0] class_rank,
  input logic [ELEME_ID_W-1:0] element_id,
  input logic [ELEME_PRIORITY_W-1:0] element_rank
);

  if (!(operation_rdy && (queue_full == 1'b0))) begin
    $display("Skip enqueue: operation_rdy=%0b queue_full=%0b time=%0t",
             operation_rdy, queue_full, $time);
    return;
  end

    enqueue_valid_i        = 1'b1;
    enqueue_class_id_i     = class_id;
    enqueue_class_rank_i   = class_rank;
    enqueue_ele_id_i       = element_id;
    enqueue_ele_rank_i     = element_rank;

  @(posedge clk);
  enqueue_valid_i <= 1'b0;

endtask

  task dequeue_task;
    @(posedge clk);
    wait(operation_rdy == 1'b1);
    enqueue_valid_i       = 1'b0;
    dequeue_valid_i        = 1'b1;
    enqueue_class_id_i     = {CLASS_ID_W{1'b0}};
    enqueue_class_rank_i   = {CLASS_PRIORITY_W{1'b0}};
    enqueue_ele_id_i       = {ELEME_ID_W{1'b0}};
    enqueue_ele_rank_i     = {ELEME_PRIORITY_W{1'b0}};

    @(posedge clk);
    enqueue_valid_i        = 1'b0;
    dequeue_valid_i         = 1'b0;
    enqueue_class_id_i     = {CLASS_ID_W{1'b0}};
    enqueue_class_rank_i   = {CLASS_PRIORITY_W{1'b0}};
    enqueue_ele_id_i       = {ELEME_ID_W{1'b0}};
    enqueue_ele_rank_i     = {ELEME_PRIORITY_W{1'b0}};

  endtask

  
  always @(*) begin
    if(enqueue_valid_i == 'b1) begin

      $display("##### write [%0d] #####",enqueue_count);

      //$display("====== class id = %04h, class rank = %04h, element id = %04h, element rank = %04h",enqueue_class_id_i, enqueue_class_rank_i, enqueue_ele_id_i, enqueue_ele_rank_i);
      $display("====== class id = %04h, element id = %04h, element rank = %04h",enqueue_class_id_i, enqueue_ele_id_i, enqueue_ele_rank_i);
      $fdisplay(enqueue_model_file, "%4h%4h",enqueue_class_id_i,enqueue_ele_id_i);
      $display("---------------Current time: %03t ns---------------\n", $time);
      enqueue_count = enqueue_count + 1'b1;
    end
  end
  
  always @(*) begin
    if(dequeue_valid_o == 'b1) begin

      $display("##### read [%0d] #####",dequeue_count);

      //$display("====== element id = %04h", dequeue_ele_id_o);
      //$fdisplay(dequeue_model_file, "%4h", dequeue_ele_id_o);

      $display("====== class id = %04h, element id = %04h",dequeue_class_id_o, dequeue_ele_id_o);
      $fdisplay(dequeue_model_file, "%4h%4h",dequeue_class_id_o, dequeue_ele_id_o);
      $display("---------------Current time: %03t ns---------------\n", $time);
      dequeue_count = dequeue_count + 1'b1;
    end
  end
  

  //=========================================================================
  //============================= check enqueue =============================
  //=========================================================================

  logic [1 + ELEME_ID_W * 3 - 1:0]            bucket_index_ram;
  logic [CLASS_ID_W + ELEME_PRIORITY_W-1:0]   bucket_index;
/*
  always @(posedge clk) begin
    if(enqueue_valid_i == 'b1) begin
      bucket_index = {enqueue_class_id_i,enqueue_ele_rank_i};
      bucket_index_ram = uifo_top_tb.u_uifo_top3.multi_pq_array_inst.index_multi_link_inst.index_ram.ram0.u_tpram_index.RAM[bucket_index];
      
      # (TIME_CYCLE*2);
      if(bucket_index_ram !=  uifo_top_tb.u_uifo_top3.multi_pq_array_inst.index_multi_link_inst.index_ram.ram0.u_tpram_index.RAM[bucket_index]) begin
        $display("##### [enqueue index right, %03t ns] #####", $time);
      end
      else begin
        $display("##### [enqueue index wrong, %03t ns] #####", $time);
        $stop;
      end
    end
  end
*/
  //always @(*) begin
  //  if(ONE_BY_ONE & uifo_top_tb.u_uifo_top3.u_ug_pq.u_systolic_block[0].u_ug_pq_systolic_block.right_shift_flag_o[1] == 1'b1) begin
  //    $display("##### [enqueue ug_pq wrong, %03t ns] #####", $time);
  //    $stop;
  //  end
  //end
endmodule