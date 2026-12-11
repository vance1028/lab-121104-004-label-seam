`timescale 1ns/1ps
module bench;
    reg clk=0;
    always #5 clk=~clk;
    reg [16:0] row;
    reg [1023:0] vectors,wave;
    wire [4:0] col_a,col_b;
    wire [3:0] tag_a,tag_b;
    wire [7:0] px_a,px_b;
    wire [2:0] out_at;
    wire active,missed,paper;
    integer fd,status,cycle;
    bench_source source(clk,row[16],row[15],row[14],row[13],row[12],row[11],row[10],row[9],row[8],
                        row[7:4],row[3:0],col_a,col_b,tag_a,tag_b,px_a,px_b,out_at,active,missed,paper);
    initial begin
        if (!$value$plusargs("vectors=%s",vectors) || !$value$plusargs("wave=%s",wave)) $finish_and_return(2);
        fd=$fopen(vectors,"r");
        if (fd==0) $finish_and_return(2);
        $dumpfile(wave);
        $dumpvars(0,bench);
        cycle=0;
        status=$fscanf(fd,"%h",row);
        while(status==1) begin
            @(posedge clk); #1;
            $display("t=%0d A=%d/%d/%h B=%d/%d/%h paper=%b cursor=%d fault=%b issued=%b",
                     cycle,tag_a,col_a,px_a,tag_b,col_b,px_b,active,out_at,missed,paper);
            cycle=cycle+1;
            @(negedge clk);
            status=$fscanf(fd,"%h",row);
        end
        if (!$feof(fd) || cycle<5) $finish_and_return(3);
        $fclose(fd);
        $finish;
    end
endmodule
