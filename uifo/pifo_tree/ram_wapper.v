
module ram_wapper #(
    parameter MEM_FUNC = 1,
    parameter free_list = 1,
    parameter ADDRW = 7,
    parameter DATAW = 15
)(
    input  wire                         clk,
    input  wire                         rst_n,
    input  wire                         wea,
    input  wire                         enb,
    input  wire  [ADDRW-1:0]            addra,
    input  wire  [ADDRW-1:0]            addrb,
    input  wire  [DATAW-1:0]            data_a_i,
    output wire  [DATAW-1:0]            data_b_o
);
/*
  // Single-Ported RAM 
  spram # (
    .ADDRW(ADDRW),
    .DATAW(DATAW)
  )
  u_spram (
    .clk(clk),
    .wren(wea),
    .addra(addra),
    .data_i(data_i),
    .data_o(data_o)
  );
*/
  // Simple Dual-Ported RAM 
  generate if (MEM_FUNC == 0) begin:ram0
    tpram   #(
          .free_list(free_list),
          .ADDRW    (ADDRW),
          .DATAW    (DATAW)
    ) u_tpram_index  (
      .clk                              (clk),
      .wea                              (wea),
      .enb                              (enb),
      .addra                            (addra),
      .addrb                            (addrb),
      .data_a_i                         (data_a_i),
      .data_b_o                         (data_b_o)
    );
  end
  else if (MEM_FUNC == 1) begin:ram1
    tpram   #(
          .free_list(free_list),
          .ADDRW    (ADDRW),
          .DATAW    (DATAW)
    ) u_tpram_bucket  (
      .clk                              (clk),
      .wea                              (wea),
      .enb                              (enb),
      .addra                            (addra),
      .addrb                            (addrb),
      .data_a_i                         (data_a_i),
      .data_b_o                         (data_b_o)
    );
  end
  else if (MEM_FUNC == 2) begin:ram2
    tpram   #(
          .free_list(free_list),
          .ADDRW    (ADDRW),
          .DATAW    (DATAW)
    ) u_tpram_free  (
      .clk                              (clk),
      .wea                              (wea),
      .enb                              (enb),
      .addra                            (addra),
      .addrb                            (addrb),
      .data_a_i                         (data_a_i),
      .data_b_o                         (data_b_o)
    );
  end
  else if (MEM_FUNC == 3) begin:ram3
    tpram   #(
          .free_list(free_list),
          .ADDRW    (ADDRW),
          .DATAW    (DATAW)
    ) u_tpram_state  (
      .clk                              (clk),
      .wea                              (wea),
      .enb                              (enb),
      .addra                            (addra),
      .addrb                            (addrb),
      .data_a_i                         (data_a_i),
      .data_b_o                         (data_b_o)
    );
  end
  else begin:error_ram
    initial begin
      $display("******************************************************");
      $display("****************[Error] No Ram Select %m**************");
      $display("******************************************************\n");
      $stop;
    end
  end
  endgenerate


endmodule