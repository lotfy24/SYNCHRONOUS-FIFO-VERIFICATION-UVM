import shared_pkg::*;
module FIFO(FIFO_if.DUT f_if);
 
localparam max_fifo_addr = $clog2(FIFO_DEPTH);	// 3 because FIFO_DEPTH=8 by default

reg [FIFO_WIDTH-1:0] mem [FIFO_DEPTH-1:0];

reg [max_fifo_addr-1:0] wr_ptr, rd_ptr;
reg [max_fifo_addr:0] count;
// write operation
always @(posedge f_if.clk or negedge f_if.rst_n) begin
	if (!f_if.rst_n) begin
		wr_ptr <= 0;
		f_if.wr_ack <=0;		// should be equal to zero aslo when reset is asserted
		f_if.overflow <=0;	// should be equal to zero aslo when reset is asserted
	end
	else if (f_if.wr_en && count < FIFO_DEPTH) begin
		mem[wr_ptr] <= f_if.data_in;
		f_if.wr_ack <= 1;
		wr_ptr <= wr_ptr + 1;
		//f_if.overflow <= 0;
	end
	else begin 
		f_if.wr_ack <= 0; 
		if (f_if.full & f_if.wr_en)
			f_if.overflow <= 1;
		else
			f_if.overflow <= 0;
	end
end
// Read operation
always @(posedge f_if.clk or negedge f_if.rst_n) begin
	if (!f_if.rst_n) begin
		rd_ptr <= 0;
		f_if.underflow<=0;	// should be zero
	end
	else if (f_if.rd_en && count != 0) begin
		f_if.data_out <= mem[rd_ptr];
		rd_ptr <= rd_ptr + 1;
	end
	else begin		// new else 
		if(f_if.rd_en && f_if.empty)begin
			f_if.underflow <= 1;
		end
		else begin
			f_if.underflow <= 0;
		end
	end
end

always @(posedge f_if.clk or negedge f_if.rst_n) begin
	if (!f_if.rst_n) begin
		count <= 0;
	end
	else begin
		if	( ({f_if.wr_en, f_if.rd_en} == 2'b10) && !f_if.full) 
			count <= count + 1;
		else if ( ({f_if.wr_en, f_if.rd_en} == 2'b01) && !f_if.empty)
			count <= count - 1;
		else if(({f_if.wr_en, f_if.rd_en} == 2'b11) && f_if.full)	// if write and reat are equal to 1 and FIFO is f_if.full read operation will be dominanted
			count <= count - 1;
		else if(({f_if.wr_en, f_if.rd_en} == 2'b11) && f_if.empty)	// if write and reat are equal to 1 and FIFO is f_if.empty write operation will be dominanted
			count <= count + 1;
	end
end

assign f_if.full = (count == FIFO_DEPTH)? 1 : 0;
assign f_if.empty = (count == 0)? 1 : 0;
assign f_if.almostfull = (count == FIFO_DEPTH-1)? 1 : 0; // count == FIFO_DEPTH-2 should be -1 not -2
assign f_if.almostempty = (count == 1)? 1 : 0;


// assertions
`ifdef SIM
	
	//Empty_Flag_Assertion
	always_comb begin 
    if(count == 0) 
        Empty_Flag_Assertion: assert final(f_if.empty == 1);
	end

	// Full_Flag_Assertion
	always_comb begin 
    if(count == FIFO_DEPTH) 
        Full_Flag_Assertion: assert final(f_if.full == 1);
	end

	// Almost_Full_Condition
	always_comb begin 
    if(count == (FIFO_DEPTH - 1)) 
        Almost_Full_Condition: assert final(f_if.almostfull == 1);
	end

	// Almost_Empty_Condition
	always_comb begin 
    if(count == 1) 
        Almost_Empty_Condition: assert final(f_if.almostempty == 1);
	end
	//Write_Acknowledge
	property p1;
	disable iff (!f_if.rst_n)
	    (@(posedge f_if.clk) (f_if.wr_en && !f_if.full) |=> f_if.wr_ack);
	endproperty
	Write_Acknowledge: assert property(p1);
	cover property(p1);

	//Overflow_Detection
	property p2;
	disable iff (!f_if.rst_n)
	    (@(posedge f_if.clk) (f_if.wr_en && f_if.full) |=> f_if.overflow);
	endproperty
	Overflow_Detection: assert property(p2);
	cover property(p2);

	//Underflow_Detection
	property p3;
	disable iff (!f_if.rst_n)
	    (@(posedge f_if.clk) (f_if.rd_en && f_if.empty) |=> f_if.underflow);
	endproperty
	Underflow_Detection: assert property(p3);
	cover property(p3);
	// write enable is high and (full & read enable) are low
	sequence seq_1;
		(((wr_ptr == $past(wr_ptr) + 1 ) || (wr_ptr == 0) )&& 
		(count == $past(count) + 1) && 
		$stable(rd_ptr));
	endsequence

	property p6;
	disable iff (!f_if.rst_n)
	    (@(posedge f_if.clk) (!f_if.rd_en && f_if.wr_en && !f_if.full) |=> seq_1);
	endproperty
	write_high_read_full_low: assert property(p6);
	cover property(p6);

	// read enable is high and (empty & write enable) are low
	sequence seq_2;
		(((rd_ptr == $past(rd_ptr) + 1) || (rd_ptr == 0)) && 
		(count == $past(count) - 1) && 
		$stable(wr_ptr));
	endsequence
	property p7;
	disable iff (!f_if.rst_n)
	    (@(posedge f_if.clk) (f_if.rd_en && !f_if.wr_en && !f_if.empty) |=> seq_2);
	endproperty
	read_high_write_empty_low: assert property(p7);
	cover property(p7);

	// read enable & write enable are high and full is high
	sequence seq_3;
		(((rd_ptr == $past(rd_ptr) + 1) || (rd_ptr == 0)) && 
		(count == $past(count) - 1));
	endsequence
	property p8;
	disable iff (!f_if.rst_n)
	    (@(posedge f_if.clk) (f_if.rd_en && f_if.wr_en && f_if.full) |=> seq_3);
	endproperty
	read__write_full_high: assert property(p8);
	cover property(p8);

	// read enable & write enable and empty are high
	sequence seq_4;
		(((wr_ptr == $past(wr_ptr) + 1) || (wr_ptr == 0)) && 
		(count == $past(count) + 1));
	endsequence
	property p9;
	disable iff (!f_if.rst_n)
	    (@(posedge f_if.clk) (f_if.rd_en && f_if.wr_en && f_if.empty) |=> seq_4);
	endproperty
	read__write_empty_high: assert property(p9);
	cover property(p9);

	// read enable & write enable are high and empty and full are low
	sequence seq_5;
		(((wr_ptr == $past(wr_ptr) + 1) || (wr_ptr == 0)) &&
		 ((rd_ptr == $past(rd_ptr) + 1) || (rd_ptr == 0)) &&
		$stable(count));
	endsequence
	property p10;
	disable iff (!f_if.rst_n)
	    (@(posedge f_if.clk) (f_if.rd_en && f_if.wr_en && !f_if.empty && !f_if.full) |=> seq_5);
	endproperty
	normal_operation: assert property(p10);
	cover property(p10);
	//After writing or reading FIFO_DEPTH entries (0 to 7), the write or read pointer should eventually wrap around back to 0
	property p11;
	disable iff (!f_if.rst_n)
	    (@(posedge f_if.clk) ((f_if.wr_en && count < FIFO_DEPTH) && (wr_ptr == FIFO_DEPTH -1 )) |=> (wr_ptr == {max_fifo_addr{1'b0}}));
	endproperty
	wr_ptr_wrap: assert property(p11);
	cover property(p11);

	property p12;
	disable iff (!f_if.rst_n)
	    (@(posedge f_if.clk) ((f_if.rd_en && (count !=0)) && (rd_ptr == FIFO_DEPTH -1 )) |=> (rd_ptr == {max_fifo_addr{1'b0}}));
	endproperty
	rd_ptr_wrap: assert property(p12);
	cover property(p12);
	//the counter (it should wrap from 8 to 0 with the reset)
	property p13;
	    (@(posedge f_if.clk) (!f_if.rst_n	) |=> count ==0 );
	endproperty
	counter_wrap: assert property(p13);
	cover property(p13);
	//Internal pointers cannot exceed the FIFO_DEPTH entries in any given time. Same applies for the counter
	property p14;
	disable iff (!f_if.rst_n)
	    (@(posedge f_if.clk) (wr_ptr < FIFO_DEPTH) );
	endproperty
	wr_ptr_threshold: assert property(p14);
	cover property(p15);
	property p15;
	disable iff (!f_if.rst_n)
	    (@(posedge f_if.clk) (rd_ptr < FIFO_DEPTH) );
	endproperty
	rd_ptr_threshold: assert property(p15);
	cover property(p15);
	property p16;
	disable iff (!f_if.rst_n)
	    (@(posedge f_if.clk) (count <= FIFO_DEPTH) );
	endproperty
	counter_threshold: assert property(p16);
	cover property(p16);
`endif
endmodule