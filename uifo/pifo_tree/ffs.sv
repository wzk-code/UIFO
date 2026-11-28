/*
 * Find first-set bits (MSb, LSb).
 */
module ffs #(
    parameter WIDTH_LOG = 4,
    localparam WIDTH = (1 << WIDTH_LOG)
) (
    input  logic [WIDTH-1:0]        x,
    output logic [WIDTH_LOG-1:0]    lsb
);

integer i, width;
logic [WIDTH-1:0] y;
logic [WIDTH-1:0] part_msb;
logic [WIDTH-1:0] part_lsb;

/*
    //======================================================
    //=============== Method 1 from 2024-NSDI-BBQ ========== Worst
    //======================================================
    // Reverse bit order for LSb detection
    always @(*) begin
        for (i = (WIDTH-1); i >= 0; i = i - 1) begin
            y[i] = x[(WIDTH-1) - i];
        end
    end

    // Trailing one (LSb) detector
    // TODO(natre): Optimize impl.
    always @(*) begin
        lsb = 0;
        part_lsb = y;
        for (i = (WIDTH_LOG-1); i >= 0; i = i - 1) begin
            width = 1 << i;
            if (|(part_lsb >> width)) begin
                lsb[i] = 1;
            end
            part_lsb = lsb[i] ? (part_lsb >> width) :
                                (part_lsb & ((1'd1 << width) - 1'd1));
        end
        lsb = ~lsb;
    end
*/

/*
    //======================================================
    //============== Method 2 from onehot-to-index ========= Middling
    //======================================================
    //
    // 1) 提取最低位1的 onehot：x & (-x)
    wire [WIDTH-1:0] lsb_oh = x & (~x + {{(WIDTH-1){1'b0}},1'b1});

    integer b;

    // 2) onehot -> index 编码（OR-树）
    // lsb[k] = OR{ lsb_oh[j] where j 的第 k 位为 1 }
    always @(*) begin
        lsb = {WIDTH_LOG{1'b0}};
        for (b = 0; b < WIDTH; b = b + 1) begin
            if (lsb_oh[b]) begin
                lsb = b[WIDTH_LOG-1:0];
            end
        end
    end
*/
    //======================================================
    //=============== Method 3 from index or tree ========== Best
    //======================================================
    // 1) 提取最低位1的 onehot：x & (-x)
    wire [WIDTH-1:0] lsb_oh = x & (~x + {{(WIDTH-1){1'b0}},1'b1});

    genvar k, j;
    generate
        for (k = 0; k < WIDTH_LOG; k = k + 1) begin : GEN_IDX_BIT
            wire [WIDTH-1:0] mask;
            for (j = 0; j < WIDTH; j = j + 1) begin : GEN_MASK
                assign mask[j] = ((j >> k) & 1) ? lsb_oh[j] : 1'b0;
            end
            assign lsb[k] = |mask;
        end
    endgenerate

endmodule
