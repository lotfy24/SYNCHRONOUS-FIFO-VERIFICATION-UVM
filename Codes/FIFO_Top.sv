import uvm_pkg::*;
`include "uvm_macros.svh"
import FIFO_test_pkg::*;
module FIFO_TOP();
// clk generation
bit clk;
initial begin
    clk=0;
    forever begin
        #1 clk = ~ clk;
    end
end
// instantation interface and RTL
FIFO_if f_if(clk);
FIFO DUT(f_if);
// run test enviroment
initial begin
    uvm_config_db#(virtual FIFO_if)::set(null,"uvm_test_top","FIFO_if",f_if);
    run_test("FIFO_test");
end

// reset_assertion
`ifdef SIM
	always_comb begin 
    if(!f_if.rst_n)begin
		reset_wr_ptr: 		assert final(DUT.wr_ptr == 0);
		reset_rd_ptr: 		assert final(DUT.rd_ptr == 0);
		reset_count: 		assert final(DUT.count == 0);
		reset_full: 		assert final(f_if.full == 0);
		reset_empty: 		assert final(f_if.empty == 1);
		reset_almostfull: 	assert final(f_if.almostfull == 0);
		reset_almostempty: 	assert final(f_if.almostempty == 0);
	end    
	end
`endif
endmodule