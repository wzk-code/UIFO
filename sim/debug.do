onerror {resume}
quietly WaveActivateNextPane {} 0
add wave -noupdate /uifo_top_tb/u_uifo_top3/clk
add wave -noupdate /uifo_top_tb/u_uifo_top3/rst_n
add wave -noupdate /uifo_top_tb/u_uifo_top3/operation_rdy_o
add wave -noupdate /uifo_top_tb/u_uifo_top3/dequeue_valid_0_i
add wave -noupdate /uifo_top_tb/u_uifo_top3/enqueue_valid_0_i
add wave -noupdate /uifo_top_tb/u_uifo_top3/enqueue_class_id_0_i
add wave -noupdate /uifo_top_tb/u_uifo_top3/enqueue_class_rank_0_i
add wave -noupdate /uifo_top_tb/u_uifo_top3/enqueue_ele_id_0_i
add wave -noupdate /uifo_top_tb/u_uifo_top3/enqueue_ele_rank_0_i
add wave -noupdate /uifo_top_tb/u_uifo_top3/dequeue_valid_0_o
add wave -noupdate /uifo_top_tb/u_uifo_top3/dequeue_class_id_0_o
add wave -noupdate /uifo_top_tb/u_uifo_top3/dequeue_ele_id_0_o
add wave -noupdate /uifo_top_tb/u_uifo_top3/queue_full_o
add wave -noupdate /uifo_top_tb/u_uifo_top3/queue_empty_o
add wave -noupdate /uifo_top_tb/u_uifo_top3/piuo_overflow_en_0_i
add wave -noupdate -radix unsigned /uifo_top_tb/u_uifo_top3/total_count
add wave -noupdate /uifo_top_tb/u_uifo_top3/ug_pq_pop
add wave -noupdate -expand -group systolic_block0 {/uifo_top_tb/u_uifo_top3/u_ug_pq/u_systolic_block[0]/u_systolic_block/right_shift_id_o}
add wave -noupdate -expand -group systolic_block0 {/uifo_top_tb/u_uifo_top3/u_ug_pq/u_systolic_block[0]/u_systolic_block/right_shift_flag_o}
add wave -noupdate -expand -group systolic_block0 {/uifo_top_tb/u_uifo_top3/u_ug_pq/u_systolic_block[0]/u_systolic_block/right_shift_data_o}
add wave -noupdate -expand -group systolic_block0 {/uifo_top_tb/u_uifo_top3/u_ug_pq/u_systolic_block[1]/u_systolic_block/right_shift_id_o}
add wave -noupdate -expand -group systolic_block0 {/uifo_top_tb/u_uifo_top3/u_ug_pq/u_systolic_block[1]/u_systolic_block/right_shift_data_o}
add wave -noupdate -expand -group systolic_block0 {/uifo_top_tb/u_uifo_top3/u_ug_pq/u_systolic_block[1]/u_systolic_block/right_shift_flag_o}
add wave -noupdate -expand -group class_level /uifo_top_tb/u_uifo_top3/pifo_class_tree_inst/u_tree_class_level/LEVEL
add wave -noupdate -expand -group class_level /uifo_top_tb/u_uifo_top3/pifo_class_tree_inst/u_tree_class_level/NEXT_LEVEL
add wave -noupdate -expand -group class_level /uifo_top_tb/u_uifo_top3/pifo_class_tree_inst/u_tree_class_level/clk
add wave -noupdate -expand -group class_level /uifo_top_tb/u_uifo_top3/pifo_class_tree_inst/u_tree_class_level/rst_n
add wave -noupdate -expand -group class_level /uifo_top_tb/u_uifo_top3/pifo_class_tree_inst/u_tree_class_level/enqueue_i
add wave -noupdate -expand -group class_level /uifo_top_tb/u_uifo_top3/pifo_class_tree_inst/u_tree_class_level/enqueue_class_id_i
add wave -noupdate -expand -group class_level /uifo_top_tb/u_uifo_top3/pifo_class_tree_inst/u_tree_class_level/enqueue_element_id_i
add wave -noupdate -expand -group class_level /uifo_top_tb/u_uifo_top3/pifo_class_tree_inst/u_tree_class_level/enqueue_rank_trunk_i
add wave -noupdate -expand -group class_level /uifo_top_tb/u_uifo_top3/pifo_class_tree_inst/u_tree_class_level/dequeue_i
add wave -noupdate -expand -group class_level /uifo_top_tb/u_uifo_top3/pifo_class_tree_inst/u_tree_class_level/dequeue_class_id_i
add wave -noupdate -expand -group class_level /uifo_top_tb/u_uifo_top3/pifo_class_tree_inst/u_tree_class_level/prefetch
add wave -noupdate -expand -group class_level /uifo_top_tb/u_uifo_top3/pifo_class_tree_inst/u_tree_class_level/state_rd_en
add wave -noupdate -expand -group class_level /uifo_top_tb/u_uifo_top3/pifo_class_tree_inst/u_tree_class_level/state_rd_addr
add wave -noupdate -expand -group class_level -radix binary /uifo_top_tb/u_uifo_top3/pifo_class_tree_inst/u_tree_class_level/state_rd_parent_rank_pq
add wave -noupdate -expand -group class_level /uifo_top_tb/u_uifo_top3/pifo_class_tree_inst/u_tree_class_level/child_rank_lsb
add wave -noupdate -expand -group class_level /uifo_top_tb/u_uifo_top3/pifo_class_tree_inst/u_tree_class_level/child_count_rd_en
add wave -noupdate -expand -group class_level /uifo_top_tb/u_uifo_top3/pifo_class_tree_inst/u_tree_class_level/child_count_rd_addr
add wave -noupdate -expand -group class_level /uifo_top_tb/u_uifo_top3/pifo_class_tree_inst/u_tree_class_level/child_count_rd_data
add wave -noupdate -expand -group class_level /uifo_top_tb/u_uifo_top3/pifo_class_tree_inst/u_tree_class_level/state_wr_en
add wave -noupdate -expand -group class_level /uifo_top_tb/u_uifo_top3/pifo_class_tree_inst/u_tree_class_level/state_wr_addr
add wave -noupdate -expand -group class_level -radix binary /uifo_top_tb/u_uifo_top3/pifo_class_tree_inst/u_tree_class_level/state_wr_parent_rank_pq
add wave -noupdate -expand -group class_level /uifo_top_tb/u_uifo_top3/pifo_class_tree_inst/u_tree_class_level/child_count_wr_en
add wave -noupdate -expand -group class_level /uifo_top_tb/u_uifo_top3/pifo_class_tree_inst/u_tree_class_level/child_count_wr_addr
add wave -noupdate -expand -group class_level /uifo_top_tb/u_uifo_top3/pifo_class_tree_inst/u_tree_class_level/child_count_wr_data
add wave -noupdate -expand -group class_level /uifo_top_tb/u_uifo_top3/pifo_class_tree_inst/u_tree_class_level/class_empty_o
add wave -noupdate -expand -group class_level /uifo_top_tb/u_uifo_top3/pifo_class_tree_inst/u_tree_class_level/parent_state_update
add wave -noupdate -expand -group class_level /uifo_top_tb/u_uifo_top3/pifo_class_tree_inst/u_tree_class_level/parent_state_update_r
add wave -noupdate -expand -group class_level /uifo_top_tb/u_uifo_top3/pifo_class_tree_inst/u_tree_class_level/enqueue_class_r
add wave -noupdate -expand -group class_level /uifo_top_tb/u_uifo_top3/pifo_class_tree_inst/u_tree_class_level/enqueue_rank_trunk_r
add wave -noupdate -expand -group class_level /uifo_top_tb/u_uifo_top3/pifo_class_tree_inst/u_tree_class_level/enqueue_element_id_r
add wave -noupdate -expand -group class_level /uifo_top_tb/u_uifo_top3/pifo_class_tree_inst/u_tree_class_level/child_node_rank
add wave -noupdate -expand -group class_level /uifo_top_tb/u_uifo_top3/pifo_class_tree_inst/u_tree_class_level/child_node_rank_r
add wave -noupdate -expand -group class_level /uifo_top_tb/u_uifo_top3/pifo_class_tree_inst/u_tree_class_level/dequeue_class_r
add wave -noupdate -expand -group class_level /uifo_top_tb/u_uifo_top3/pifo_class_tree_inst/u_tree_class_level/dequeue_child_rank_r
add wave -noupdate -expand -group class_level /uifo_top_tb/u_uifo_top3/pifo_class_tree_inst/u_tree_class_level/last_one
add wave -noupdate -expand -group class_level /uifo_top_tb/u_uifo_top3/pifo_class_tree_inst/u_tree_class_level/next_enqueue_o
add wave -noupdate -expand -group class_level /uifo_top_tb/u_uifo_top3/pifo_class_tree_inst/u_tree_class_level/next_enqueue_rank_trunk_o
add wave -noupdate -expand -group class_level /uifo_top_tb/u_uifo_top3/pifo_class_tree_inst/u_tree_class_level/next_enqueue_element_id_o
add wave -noupdate -expand -group class_level /uifo_top_tb/u_uifo_top3/pifo_class_tree_inst/u_tree_class_level/next_dequeue_o
add wave -noupdate -expand -group class_level /uifo_top_tb/u_uifo_top3/pifo_class_tree_inst/u_tree_class_level/next_dequeue_rank_trunk_o
add wave -noupdate -expand -group last_level /uifo_top_tb/u_uifo_top3/pifo_class_tree_inst/u_tree_last_level/CLASS_ID_W
add wave -noupdate -expand -group last_level /uifo_top_tb/u_uifo_top3/pifo_class_tree_inst/u_tree_last_level/RANK_W
add wave -noupdate -expand -group last_level /uifo_top_tb/u_uifo_top3/pifo_class_tree_inst/u_tree_last_level/Tree_WIDTH
add wave -noupdate -expand -group last_level /uifo_top_tb/u_uifo_top3/pifo_class_tree_inst/u_tree_last_level/LEVEL
add wave -noupdate -expand -group last_level /uifo_top_tb/u_uifo_top3/pifo_class_tree_inst/u_tree_last_level/ELEME_ID_W
add wave -noupdate -expand -group last_level /uifo_top_tb/u_uifo_top3/pifo_class_tree_inst/u_tree_last_level/COUNT_W
add wave -noupdate -expand -group last_level /uifo_top_tb/u_uifo_top3/pifo_class_tree_inst/u_tree_last_level/NEXT_LEVEL
add wave -noupdate -expand -group last_level /uifo_top_tb/u_uifo_top3/pifo_class_tree_inst/u_tree_last_level/PAD_W
add wave -noupdate -expand -group last_level /uifo_top_tb/u_uifo_top3/pifo_class_tree_inst/u_tree_last_level/clk
add wave -noupdate -expand -group last_level /uifo_top_tb/u_uifo_top3/pifo_class_tree_inst/u_tree_last_level/rst_n
add wave -noupdate -expand -group last_level /uifo_top_tb/u_uifo_top3/pifo_class_tree_inst/u_tree_last_level/enqueue_i
add wave -noupdate -expand -group last_level /uifo_top_tb/u_uifo_top3/pifo_class_tree_inst/u_tree_last_level/enqueue_rank_trunk_i
add wave -noupdate -expand -group last_level /uifo_top_tb/u_uifo_top3/pifo_class_tree_inst/u_tree_last_level/enqueue_element_id_i
add wave -noupdate -expand -group last_level /uifo_top_tb/u_uifo_top3/pifo_class_tree_inst/u_tree_last_level/dequeue_i
add wave -noupdate -expand -group last_level /uifo_top_tb/u_uifo_top3/pifo_class_tree_inst/u_tree_last_level/dequeue_rank_trunk_i
add wave -noupdate -expand -group last_level /uifo_top_tb/u_uifo_top3/pifo_class_tree_inst/u_tree_last_level/dequeue_element_id_o
add wave -noupdate -expand -group last_level /uifo_top_tb/u_uifo_top3/pifo_class_tree_inst/u_tree_last_level/dequeue_valid_o
add wave -noupdate -expand -group last_level /uifo_top_tb/u_uifo_top3/pifo_class_tree_inst/u_tree_last_level/state_rd_en
add wave -noupdate -expand -group last_level /uifo_top_tb/u_uifo_top3/pifo_class_tree_inst/u_tree_last_level/state_rd_addr
add wave -noupdate -expand -group last_level /uifo_top_tb/u_uifo_top3/pifo_class_tree_inst/u_tree_last_level/state_rd_parent_rank_pq
add wave -noupdate -expand -group last_level /uifo_top_tb/u_uifo_top3/pifo_class_tree_inst/u_tree_last_level/state_wr_en
add wave -noupdate -expand -group last_level /uifo_top_tb/u_uifo_top3/pifo_class_tree_inst/u_tree_last_level/state_wr_addr
add wave -noupdate -expand -group last_level /uifo_top_tb/u_uifo_top3/pifo_class_tree_inst/u_tree_last_level/state_wr_parent_rank_pq
add wave -noupdate -expand -group last_level /uifo_top_tb/u_uifo_top3/pifo_class_tree_inst/u_tree_last_level/enqueue_rank_trunk_r
add wave -noupdate -expand -group last_level /uifo_top_tb/u_uifo_top3/pifo_class_tree_inst/u_tree_last_level/enqueue_element_id_r
add wave -noupdate -expand -group last_level /uifo_top_tb/u_uifo_top3/pifo_class_tree_inst/u_tree_last_level/parent_node_rank
add wave -noupdate -expand -group last_level /uifo_top_tb/u_uifo_top3/pifo_class_tree_inst/u_tree_last_level/parent_node_rank_r
add wave -noupdate -expand -group last_level /uifo_top_tb/u_uifo_top3/pifo_class_tree_inst/u_tree_last_level/child_node_rank
add wave -noupdate -expand -group last_level /uifo_top_tb/u_uifo_top3/pifo_class_tree_inst/u_tree_last_level/child_node_rank_r
add wave -noupdate -expand -group last_level /uifo_top_tb/u_uifo_top3/pifo_class_tree_inst/u_tree_last_level/dequeue_parent_node
add wave -noupdate -expand -group last_level /uifo_top_tb/u_uifo_top3/pifo_class_tree_inst/u_tree_last_level/dequeue_parent_node_r
add wave -noupdate -expand -group last_level /uifo_top_tb/u_uifo_top3/pifo_class_tree_inst/u_tree_last_level/dequeue_child_rank_r
add wave -noupdate -expand -group last_level /uifo_top_tb/u_uifo_top3/pifo_class_tree_inst/u_tree_last_level/parent_state_update
add wave -noupdate -expand -group last_level /uifo_top_tb/u_uifo_top3/pifo_class_tree_inst/u_tree_last_level/parent_state_update_r
add wave -noupdate -expand -group last_level /uifo_top_tb/u_uifo_top3/pifo_class_tree_inst/u_tree_last_level/last_one
add wave -noupdate -expand -group last_level /uifo_top_tb/u_uifo_top3/pifo_class_tree_inst/u_tree_last_level/dequeue_child_rank
add wave -noupdate -expand -group last_level /uifo_top_tb/u_uifo_top3/pifo_class_tree_inst/u_tree_last_level/dequeue_rank_trunk
add wave -noupdate -group index_multi_link /uifo_top_tb/u_uifo_top3/pifo_class_tree_inst/u_tree_last_level/index_multi_link_inst/BUCKET_CAPACITY
add wave -noupdate -group index_multi_link /uifo_top_tb/u_uifo_top3/pifo_class_tree_inst/u_tree_last_level/index_multi_link_inst/BUCKET_WIDTH
add wave -noupdate -group index_multi_link /uifo_top_tb/u_uifo_top3/pifo_class_tree_inst/u_tree_last_level/index_multi_link_inst/DATAW
add wave -noupdate -group index_multi_link /uifo_top_tb/u_uifo_top3/pifo_class_tree_inst/u_tree_last_level/index_multi_link_inst/BUCKET_W
add wave -noupdate -group index_multi_link /uifo_top_tb/u_uifo_top3/pifo_class_tree_inst/u_tree_last_level/index_multi_link_inst/COUNT_W
add wave -noupdate -group index_multi_link /uifo_top_tb/u_uifo_top3/pifo_class_tree_inst/u_tree_last_level/index_multi_link_inst/INDEX_W
add wave -noupdate -group index_multi_link /uifo_top_tb/u_uifo_top3/pifo_class_tree_inst/u_tree_last_level/index_multi_link_inst/clk
add wave -noupdate -group index_multi_link /uifo_top_tb/u_uifo_top3/pifo_class_tree_inst/u_tree_last_level/index_multi_link_inst/rst_n
add wave -noupdate -group index_multi_link /uifo_top_tb/u_uifo_top3/pifo_class_tree_inst/u_tree_last_level/index_multi_link_inst/enqueue_i
add wave -noupdate -group index_multi_link /uifo_top_tb/u_uifo_top3/pifo_class_tree_inst/u_tree_last_level/index_multi_link_inst/enqueue_link_id_i
add wave -noupdate -group index_multi_link /uifo_top_tb/u_uifo_top3/pifo_class_tree_inst/u_tree_last_level/index_multi_link_inst/data_a_i
add wave -noupdate -group index_multi_link /uifo_top_tb/u_uifo_top3/pifo_class_tree_inst/u_tree_last_level/index_multi_link_inst/dequeue_i
add wave -noupdate -group index_multi_link /uifo_top_tb/u_uifo_top3/pifo_class_tree_inst/u_tree_last_level/index_multi_link_inst/dequeue_link_id_i
add wave -noupdate -group index_multi_link /uifo_top_tb/u_uifo_top3/pifo_class_tree_inst/u_tree_last_level/index_multi_link_inst/data_b_o
add wave -noupdate -group index_multi_link /uifo_top_tb/u_uifo_top3/pifo_class_tree_inst/u_tree_last_level/index_multi_link_inst/dequeue_valid_o
add wave -noupdate -group index_multi_link /uifo_top_tb/u_uifo_top3/pifo_class_tree_inst/u_tree_last_level/index_multi_link_inst/list_empty_o
add wave -noupdate -group index_multi_link /uifo_top_tb/u_uifo_top3/pifo_class_tree_inst/u_tree_last_level/index_multi_link_inst/bucket_full_o
add wave -noupdate -group index_multi_link /uifo_top_tb/u_uifo_top3/pifo_class_tree_inst/u_tree_last_level/index_multi_link_inst/enqueue_link_id_r
add wave -noupdate -group index_multi_link /uifo_top_tb/u_uifo_top3/pifo_class_tree_inst/u_tree_last_level/index_multi_link_inst/dequeue_link_id_r
add wave -noupdate -group index_multi_link /uifo_top_tb/u_uifo_top3/pifo_class_tree_inst/u_tree_last_level/index_multi_link_inst/index_rd_en
add wave -noupdate -group index_multi_link /uifo_top_tb/u_uifo_top3/pifo_class_tree_inst/u_tree_last_level/index_multi_link_inst/index_rd_addr
add wave -noupdate -group index_multi_link /uifo_top_tb/u_uifo_top3/pifo_class_tree_inst/u_tree_last_level/index_multi_link_inst/field_flag_rd
add wave -noupdate -group index_multi_link /uifo_top_tb/u_uifo_top3/pifo_class_tree_inst/u_tree_last_level/index_multi_link_inst/field_ele_count_rd
add wave -noupdate -group index_multi_link /uifo_top_tb/u_uifo_top3/pifo_class_tree_inst/u_tree_last_level/index_multi_link_inst/field_head_addr_rd
add wave -noupdate -group index_multi_link /uifo_top_tb/u_uifo_top3/pifo_class_tree_inst/u_tree_last_level/index_multi_link_inst/field_tail_addr_rd
add wave -noupdate -group index_multi_link /uifo_top_tb/u_uifo_top3/pifo_class_tree_inst/u_tree_last_level/index_multi_link_inst/enqueue_addr
add wave -noupdate -group index_multi_link /uifo_top_tb/u_uifo_top3/pifo_class_tree_inst/u_tree_last_level/index_multi_link_inst/index_wr_en
add wave -noupdate -group index_multi_link /uifo_top_tb/u_uifo_top3/pifo_class_tree_inst/u_tree_last_level/index_multi_link_inst/index_wr_addr
add wave -noupdate -group index_multi_link /uifo_top_tb/u_uifo_top3/pifo_class_tree_inst/u_tree_last_level/index_multi_link_inst/field_flag_wr
add wave -noupdate -group index_multi_link /uifo_top_tb/u_uifo_top3/pifo_class_tree_inst/u_tree_last_level/index_multi_link_inst/field_ele_count_wr
add wave -noupdate -group index_multi_link /uifo_top_tb/u_uifo_top3/pifo_class_tree_inst/u_tree_last_level/index_multi_link_inst/field_head_addr_wr
add wave -noupdate -group index_multi_link /uifo_top_tb/u_uifo_top3/pifo_class_tree_inst/u_tree_last_level/index_multi_link_inst/field_tail_addr_wr
add wave -noupdate -group multi_list /uifo_top_tb/u_uifo_top3/pifo_class_tree_inst/u_tree_last_level/index_multi_link_inst/multi_list_inst/ADDRW
add wave -noupdate -group multi_list /uifo_top_tb/u_uifo_top3/pifo_class_tree_inst/u_tree_last_level/index_multi_link_inst/multi_list_inst/DATAW
add wave -noupdate -group multi_list /uifo_top_tb/u_uifo_top3/pifo_class_tree_inst/u_tree_last_level/index_multi_link_inst/multi_list_inst/clk
add wave -noupdate -group multi_list /uifo_top_tb/u_uifo_top3/pifo_class_tree_inst/u_tree_last_level/index_multi_link_inst/multi_list_inst/rst_n
add wave -noupdate -group multi_list /uifo_top_tb/u_uifo_top3/pifo_class_tree_inst/u_tree_last_level/index_multi_link_inst/multi_list_inst/wr_en_i
add wave -noupdate -group multi_list /uifo_top_tb/u_uifo_top3/pifo_class_tree_inst/u_tree_last_level/index_multi_link_inst/multi_list_inst/data_a_i
add wave -noupdate -group multi_list /uifo_top_tb/u_uifo_top3/pifo_class_tree_inst/u_tree_last_level/index_multi_link_inst/multi_list_inst/wr_addr_o
add wave -noupdate -group multi_list /uifo_top_tb/u_uifo_top3/pifo_class_tree_inst/u_tree_last_level/index_multi_link_inst/multi_list_inst/wr_buf_en
add wave -noupdate -group multi_list /uifo_top_tb/u_uifo_top3/pifo_class_tree_inst/u_tree_last_level/index_multi_link_inst/multi_list_inst/wr_buf_addr
add wave -noupdate -group multi_list /uifo_top_tb/u_uifo_top3/pifo_class_tree_inst/u_tree_last_level/index_multi_link_inst/multi_list_inst/wr_buf_data
add wave -noupdate -group multi_list /uifo_top_tb/u_uifo_top3/pifo_class_tree_inst/u_tree_last_level/index_multi_link_inst/multi_list_inst/wr_list_en
add wave -noupdate -group multi_list /uifo_top_tb/u_uifo_top3/pifo_class_tree_inst/u_tree_last_level/index_multi_link_inst/multi_list_inst/wr_list_addr
add wave -noupdate -group multi_list /uifo_top_tb/u_uifo_top3/pifo_class_tree_inst/u_tree_last_level/index_multi_link_inst/multi_list_inst/wr_list_data
add wave -noupdate -group multi_list /uifo_top_tb/u_uifo_top3/pifo_class_tree_inst/u_tree_last_level/index_multi_link_inst/multi_list_inst/rd_free_list_en
add wave -noupdate -group multi_list /uifo_top_tb/u_uifo_top3/pifo_class_tree_inst/u_tree_last_level/index_multi_link_inst/multi_list_inst/rd_free_list_data
add wave -noupdate -group multi_list /uifo_top_tb/u_uifo_top3/pifo_class_tree_inst/u_tree_last_level/index_multi_link_inst/multi_list_inst/pre_bucket
add wave -noupdate -group multi_list /uifo_top_tb/u_uifo_top3/pifo_class_tree_inst/u_tree_last_level/index_multi_link_inst/multi_list_inst/rd_en_i
add wave -noupdate -group multi_list -radix hexadecimal /uifo_top_tb/u_uifo_top3/pifo_class_tree_inst/u_tree_last_level/index_multi_link_inst/multi_list_inst/rd_addr_i
add wave -noupdate -group multi_list /uifo_top_tb/u_uifo_top3/pifo_class_tree_inst/u_tree_last_level/index_multi_link_inst/multi_list_inst/data_b_o
add wave -noupdate -group multi_list /uifo_top_tb/u_uifo_top3/pifo_class_tree_inst/u_tree_last_level/index_multi_link_inst/multi_list_inst/data_valid_o
add wave -noupdate -group multi_list /uifo_top_tb/u_uifo_top3/pifo_class_tree_inst/u_tree_last_level/index_multi_link_inst/multi_list_inst/new_head_addr_o
add wave -noupdate -group multi_list /uifo_top_tb/u_uifo_top3/pifo_class_tree_inst/u_tree_last_level/index_multi_link_inst/multi_list_inst/bucket_full_o
add wave -noupdate -group multi_list /uifo_top_tb/u_uifo_top3/pifo_class_tree_inst/u_tree_last_level/index_multi_link_inst/multi_list_inst/rd_buf_en
add wave -noupdate -group multi_list /uifo_top_tb/u_uifo_top3/pifo_class_tree_inst/u_tree_last_level/index_multi_link_inst/multi_list_inst/rd_buf_addr
add wave -noupdate -group multi_list /uifo_top_tb/u_uifo_top3/pifo_class_tree_inst/u_tree_last_level/index_multi_link_inst/multi_list_inst/rd_buf_data
add wave -noupdate -group multi_list /uifo_top_tb/u_uifo_top3/pifo_class_tree_inst/u_tree_last_level/index_multi_link_inst/multi_list_inst/rd_list_en
add wave -noupdate -group multi_list /uifo_top_tb/u_uifo_top3/pifo_class_tree_inst/u_tree_last_level/index_multi_link_inst/multi_list_inst/rd_list_addr
add wave -noupdate -group multi_list /uifo_top_tb/u_uifo_top3/pifo_class_tree_inst/u_tree_last_level/index_multi_link_inst/multi_list_inst/rd_list_data
add wave -noupdate -group multi_list /uifo_top_tb/u_uifo_top3/pifo_class_tree_inst/u_tree_last_level/index_multi_link_inst/multi_list_inst/wr_free_list_en
add wave -noupdate -group multi_list /uifo_top_tb/u_uifo_top3/pifo_class_tree_inst/u_tree_last_level/index_multi_link_inst/multi_list_inst/wr_free_list_data
add wave -noupdate -group multi_list /uifo_top_tb/u_uifo_top3/pifo_class_tree_inst/u_tree_last_level/index_multi_link_inst/multi_list_inst/full
add wave -noupdate -group multi_list /uifo_top_tb/u_uifo_top3/pifo_class_tree_inst/u_tree_last_level/index_multi_link_inst/multi_list_inst/empty
TreeUpdate [SetDefaultTree]
WaveRestoreCursors {{Cursor 1} {184 ns} 0}
quietly wave cursor active 1
configure wave -namecolwidth 218
configure wave -valuecolwidth 153
configure wave -justifyvalue left
configure wave -signalnamewidth 1
configure wave -snapdistance 10
configure wave -datasetprefix 0
configure wave -rowmargin 4
configure wave -childrowmargin 2
configure wave -gridoffset 0
configure wave -gridperiod 1
configure wave -griddelta 40
configure wave -timeline 0
configure wave -timelineunits ns
update
WaveRestoreZoom {0 ns} {312 ns}
