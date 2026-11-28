
module simple_fifo #(
    parameter WIDTH = 8,
    parameter DEPTH = 8,
    parameter ADDR_W = (DEPTH <= 1) ? 1 : $clog2(DEPTH)
)(
    input  wire             clk,
    input  wire             rst_n,
    
    input  wire             wr_en,
    input  wire [WIDTH-1:0] wr_data,

    input  wire             rd_en,
    output wire [WIDTH-1:0] rd_data,

    output wire             full,
    output wire             empty,
    output wire [ADDR_W:0]  count_o
);
    reg [WIDTH-1:0] mem [0:DEPTH-1];
    reg [ADDR_W-1:0] wr_ptr;
    reg [ADDR_W-1:0] rd_ptr;
    reg [ADDR_W:0]   count;

    assign full = (count == DEPTH);
    assign empty = (count == 0);
    assign rd_data = mem[rd_ptr];
    assign count_o = count;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            wr_ptr <= 0;
            rd_ptr <= 0;
            count  <= 0;
        end else begin
            case ({wr_en && !full, rd_en && !empty})
                2'b10: begin
                    mem[wr_ptr] <= wr_data;
                    wr_ptr <= (wr_ptr == DEPTH-1) ? {ADDR_W{1'b0}} : (wr_ptr + 1'b1);
                    count  <= count + 1'b1;
                end
                2'b01: begin
                    rd_ptr <= (rd_ptr == DEPTH-1) ? {ADDR_W{1'b0}} : (rd_ptr + 1'b1);
                    count  <= count - 1'b1;
                end
                2'b11: begin
                    mem[wr_ptr] <= wr_data;
                    wr_ptr <= (wr_ptr == DEPTH-1) ? {ADDR_W{1'b0}} : (wr_ptr + 1'b1);
                    rd_ptr <= (rd_ptr == DEPTH-1) ? {ADDR_W{1'b0}} : (rd_ptr + 1'b1);
                end
                default: begin
                end
            endcase
        end
    end
endmodule
