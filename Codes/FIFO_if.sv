import shared_pkg::*;
interface FIFO_if(clk);
// interface input
input bit clk;
// Desgin input ports
logic [FIFO_WIDTH-1:0] data_in;
logic wr_en, rd_en,rst_n;
// Desgin output ports
logic [FIFO_WIDTH-1:0] data_out;
logic full, empty, almostfull, almostempty,underflow,wr_ack, overflow;
// adjust modport for design, testbench and monitor
modport DUT(input data_in,wr_en, rd_en, clk,rst_n,output full, empty, almostfull, almostempty, wr_ack, overflow, underflow, data_out);

endinterface