`timescale 1ns/1ps
module bench_source(
    input wire clk, input wire reset, input wire [6:0] drive,
    input wire [23:0] data,
    output wire [7:0] flags, output wire [15:0] reading
);

    reg [7:0] column,pixel;
    reg [3:0] strip;
    reg accepted;
    assign flags={strip,drive[3:1],accepted};
    assign reading={column,pixel};
    always @(posedge clk) begin
        if(reset) begin column<=0; pixel<=0; strip<=0; accepted<=0; end
        else begin
            accepted<=0;
            if(drive[0]) begin
                column<=drive[1] ? column-1'b1 : column+1'b1;
                strip<=data[19:16]; pixel<=data[7:0];
                accepted<=1;
            end
            if(drive[3]) column<=data[15:8];
        end
    end

endmodule
