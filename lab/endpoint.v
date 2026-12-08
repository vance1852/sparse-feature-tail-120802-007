`timescale 1ns/1ps
// 消费端的连拍请求与源端补件共用台架时标。
module feature_endpoint_tb;
    reg clk=0, stall, ready0=1, ready1=1;
    reg ref_active=0, changed=0;
    integer t, nominal0=0,nominal1=0,shared_block_uses=0;
    always #5 clk=~clk;
    initial begin
        stall=$test$plusargs("backpressure");
        $dumpfile("out/endpoint.vcd"); $dumpvars(0,feature_endpoint_tb);
        for(t=0;t<64;t=t+1) begin
            @(negedge clk);
            ready0=!(stall && t>=16 && t<24);
            ready1=!(stall && t>=22 && t<30);
            ref_active=t>=12 && t<40;
            changed=stall && t==23;
            if(ready0 && ref_active) nominal0=nominal0+1;
            if(ready1 && ref_active) nominal1=nominal1+1;
            if(!ready0 && !ready1 && ref_active && changed) shared_block_uses=shared_block_uses+1;
        end
        $display("活动时段可领取拍 A=%0d B=%0d 更正撞到双停收=%0d",
                 nominal0,nominal1,shared_block_uses);
        if ((!stall && nominal0!=28) || (stall && (nominal0!=20 || shared_block_uses!=1)))
            $finish_and_return(1);
        $finish;
    end
endmodule
