module sync_fifo #(
    parameter free_list = 1,
    parameter ADDRW = 8,          // FIFO深度（可配置，≥1）
    parameter DATAW = 8           // 数据位宽（可配置）
)(
    input   wire              clk,                    // 时钟信号（同步所有操作）
    input   wire              rst_n,                  // 异步复位（低有效，初始化所有状态）
    // 写接口
    input   wire              write_en,               // 写使能（高有效，触发写操作）
    input   wire [DATAW-1:0]  data_in,                // 待写入的数据
    output  reg               full,                   // FIFO满标志（高有效，禁止继续写）
    // 读接口
    input   wire              read_en,                // 读使能（高有效，触发读操作）
    output  wire [DATAW-1:0]  data_out,               // 读出的数据
    output  reg               empty                   // FIFO空标志（高有效，禁止继续读）
);

//********************************************************************//
// 参数推导：地址位宽、计数器位宽
//********************************************************************//
localparam CNT_WIDTH = ADDRW + 1; // 计数器位宽

//********************************************************************//
// 双端口RAM：同步读写，存储FIFO数据
//********************************************************************//

//********************************************************************//
// 状态寄存器：写指针、读指针、写计数器、读计数器
//********************************************************************//
reg [ADDRW-1:0]     wptr; // 写指针（循环指向RAM地址）
reg [ADDRW-1:0]     rptr; // 读指针（循环指向RAM地址）
//reg [CNT_WIDTH-1:0] wcnt; // 写计数器（记录总写入次数）
reg [CNT_WIDTH-1:0] rcnt; // 读计数器（记录总读取次数）
reg [CNT_WIDTH-1:0] left_cnt; 
//********************************************************************//
// 核心逻辑：写操作、读操作、状态更新
//********************************************************************//

  /************************** 写操作 **************************/
  always @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin// 复位初始化：所有指针归零，计数器归零，空标志有效，满标志无效
      wptr <= {ADDRW{1'b1}};
      //wcnt <= 'b0;
    end 
    else if (write_en && !full) begin
      wptr <= wptr + 1'b1; // 写指针循环递增
      //wcnt <= wcnt + 1'b1; // 写计数器递增
    end
    else begin
      wptr <= wptr;
      //wcnt <= wcnt;
    end
  end

  /************************** 读操作 **************************/
  always @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin// 复位初始化：所有指针归零，计数器归零，空标志有效，满标志无效
      rptr <= 'b0;
      rcnt <= 'b0;
    end else if (read_en && !empty) begin
      rptr <= rptr + 1'b1; // 读指针循环递增
      rcnt <= rcnt + 1'b1;           // 读计数器递增
    end
    else begin
      rptr <= rptr;
      rcnt <= rcnt;
    end
  end

  /************************** 空满标志更新 **************************/
  always @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
        full  <= 1'b1;
    end 
    else if(left_cnt == {CNT_WIDTH-1{1'b1}})begin
        full  <= 1'b1;
    end
    else begin
        full  <= 1'b0;
    end
  end
  
  always @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
        empty <= 1'b0;
    end 
    else if(left_cnt == {CNT_WIDTH{1'b0}})begin
        empty  <= 1'b1;
    end
    else begin
        empty <= 1'b0;
    end
  end

  always @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
      left_cnt <= {CNT_WIDTH-1{1'b1}};
    end 
    else if (read_en & write_en) begin
      left_cnt <= left_cnt;
    end
    else if (read_en) begin
      left_cnt <= left_cnt - 1'b1;
    end
    else if (write_en) begin
      left_cnt <= left_cnt + 1'b1;
    end
    else begin
      left_cnt <= left_cnt;
    end
  end

  ram_wapper # (
    .MEM_FUNC(2),
    .free_list(free_list),
    .ADDRW(ADDRW),
    .DATAW(DATAW)
  )
  ram_wapper_inst (
    .clk                  (clk),
    .rst_n                (rst_n),
    .wea                  (write_en),
    .enb                  (read_en),
    .addra                (wptr),
    .addrb                (rptr),
    .data_a_i             (data_in),
    .data_b_o             (data_out)
  );
endmodule