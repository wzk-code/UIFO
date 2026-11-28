module tpram #(
    parameter free_list = 1,
    parameter ADDRW = 8,
    parameter DATAW = 16
)(
    input  wire                       clk,

    input  wire                       wea,        //enable write signal of channel a
    input  wire                       enb,        //enable signal of channel b

    input  wire  [ADDRW-1:0]          addra,      //address of channel a
    input  wire  [ADDRW-1:0]          addrb,      //address of channle b

    input  wire  [DATAW-1:0]          data_a_i,   //data input of channel a
    output reg   [DATAW-1:0]          data_b_o    //data output of channel b
);
    //(* RAM_STYLE="block"*) reg [DATAW-1:0] RAM [0:((1<<ADDRW)-1)];         //DATAWIDTH = 16, DEPTH = 256 = 2^8
    reg [DATAW-1:0] RAM [0:((1<<ADDRW)-1)];         //DATAWIDTH = 16, DEPTH = 256 = 2^8

    integer i;
    initial begin
        for (i = 0; i < 1<<ADDRW; i = i + 1) begin
            if (free_list == 1) begin
                RAM[i] = i + 1'b1;
            end
            else begin
                RAM[i] = {DATAW{1'b0}};
            end
        end
        data_b_o = 'b0;
    end

    always @(posedge clk) begin     //write channel
        if(wea) begin
            RAM[addra] <= data_a_i;
        end
    end

    always @(posedge clk) begin    //read channel
        if(enb) begin
            data_b_o <= RAM[addrb];
        end
    end
endmodule