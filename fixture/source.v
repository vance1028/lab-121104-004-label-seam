`timescale 1ns/1ps
module bench_source(input wire clk, cold, start_a, start_b, run_a, run_b,
    input wire reverse_b, input wire printer_start, input wire printer_provide,
    input wire printer_stall, input wire [3:0] strip_a, strip_b,
    output reg [4:0] column_a, column_b, output reg [3:0] tag_a, tag_b,
    output wire [7:0] pixel_a, pixel_b, output reg [2:0] print_cursor,
    output reg printing, missed, receipted);
    assign pixel_a = {3'b0,column_a} ^ {tag_a,tag_a};
    assign pixel_b = {3'b0,column_b} ^ {tag_b,tag_b};
    always @(posedge clk) begin
        if(cold) begin column_a<=0; column_b<=0; tag_a<=0; tag_b<=0; end
        else begin
            if(start_a) begin column_a<=0; tag_a<=strip_a; end
            else if(run_a) column_a<=column_a+1'b1;
            if(start_b) begin column_b<=reverse_b ? 15 : 0; tag_b<=strip_b; end
            else if(run_b) column_b<=reverse_b ? column_b-1'b1 : column_b+1'b1;
        end
    end
    always @(posedge clk) begin
        if(cold) begin printing<=0; missed<=0; receipted<=0; print_cursor<=0; end
        else begin
            receipted<=0;
            if(printer_start && !printing) begin printing<=1; missed<=0; print_cursor<=0; end
            else if(printing && !printer_stall) begin
                if(!printer_provide) begin missed<=1; printing<=0; end
                else if(print_cursor==7) begin receipted<=1; printing<=0; end
                else print_cursor<=print_cursor+1'b1;
            end
        end
    end
endmodule
