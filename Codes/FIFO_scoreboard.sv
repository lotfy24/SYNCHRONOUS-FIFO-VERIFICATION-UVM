package FIFO_scoreboard_pkg;
import uvm_pkg::*;
import shared_pkg::*;
import FIFO_sequence_item_pkg::*;
`include "uvm_macros.svh"
class FIFO_scoreboard extends uvm_scoreboard;
 // register FIFO_monitor class in the factory
`uvm_component_utils(FIFO_scoreboard)

uvm_analysis_export #(FIFO_sequence_item) sb_export;
uvm_tlm_analysis_fifo #(FIFO_sequence_item) sb_FIFO;
FIFO_sequence_item seq_item_sb;


// Reference model variables
bit [FIFO_WIDTH-1:0] data_out_ref;
bit full_ref, empty_ref, almostfull_ref, almostempty_ref,underflow_ref,wr_ack_ref, overflow_ref;
bit [FIFO_WIDTH-1:0] FIFO_queue[$];	// QUEUE act as a FIFO
int count;
bit [6:0] flags_DUT,Flags_Expected;

function new(string name = "FIFO_scoreboard", uvm_component parent = null);
    super.new(name,parent);
endfunction

function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    sb_export = new("sb_export",this);
    sb_FIFO = new("sb_FIFO",this);
endfunction

function void connect_phase(uvm_phase phase);
    super.build_phase(phase);
    sb_export.connect(sb_FIFO.analysis_export);
endfunction


task run_phase(uvm_phase phase);
    super.run_phase(phase);
    forever begin
        sb_FIFO.get(seq_item_sb);

        reference_model(seq_item_sb);

        flags_DUT = {seq_item_sb.full, seq_item_sb.empty, seq_item_sb.almostfull, seq_item_sb.almostempty,
                    seq_item_sb.underflow,seq_item_sb.wr_ack,seq_item_sb.overflow};

        Flags_Expected = {full_ref, empty_ref, almostfull_ref, almostempty_ref,underflow_ref,wr_ack_ref, overflow_ref};
		
		if((data_out_ref != seq_item_sb.data_out) || (flags_DUT != Flags_Expected))begin
			`uvm_error("run_phase",$sformatf("comparison failed,transaction recived by the dut:%s
                        while the data_out_ref:%d and Flags_Expected:%b",
                        seq_item_sb.convert2string(),data_out_ref,Flags_Expected));
            error_count = error_count + 1;
		end
        else begin
           `uvm_info("run_phase",$sformatf("correct output :%s",seq_item_sb.convert2string()),UVM_HIGH);
            correct_count = correct_count + 1;
        end
    end
endtask
// reference_model function
function void reference_model(FIFO_sequence_item seq_item_sb);	
			// FIFO__Write
			if(!seq_item_sb.rst_n)begin
				overflow_ref =0;
				wr_ack_ref =0;
				FIFO_queue.delete();
			end
			else if(seq_item_sb.wr_en && count < FIFO_DEPTH) begin
				FIFO_queue.push_back(seq_item_sb.data_in);
            	wr_ack_ref = 1;
				//overflow_ref = 0;
			end
			else begin
				wr_ack_ref = 0;
				//FIFO__Overflow
				if (full_ref && seq_item_sb.wr_en)begin
					overflow_ref = 1;
				end	
            	else begin
					overflow_ref = 0;
				end			
			end
			// FIFO__Read
			if(!seq_item_sb.rst_n)begin
				underflow_ref =0;
			end
			else if(seq_item_sb.rd_en && count != 0) begin
				data_out_ref = FIFO_queue.pop_front();
			end
			else begin
				//FIFO__Underflow
				if (seq_item_sb.rd_en && empty_ref)begin
					underflow_ref = 1;
				end	
            	else begin
					underflow_ref = 0;
				end			
			end

			// counter handeling
			if (!seq_item_sb.rst_n) begin
            		count = 0;
            	end
            	else begin
            		if	( ({seq_item_sb.wr_en, seq_item_sb.rd_en} == 2'b10) && !full_ref) 
            			count = count + 1;
            		else if ( ({seq_item_sb.wr_en, seq_item_sb.rd_en} == 2'b01) && !empty_ref)
            			count = count - 1;
            		else if(({seq_item_sb.wr_en, seq_item_sb.rd_en} == 2'b11) && full_ref)	// if write and read are equal to 1 and FIFO_ is full, read operation will be dominanted
            			count = count - 1;
            		else if(({seq_item_sb.wr_en, seq_item_sb.rd_en} == 2'b11) && empty_ref)	// if write and read are equal to 1 and FIFO_ is empty, write operation will be dominanted
            			count = count + 1;
            	end
				// combinational outputs handling
				//FIFO__Full
				full_ref = (count == FIFO_DEPTH)? 1 : 0;
				//FIFO__Empty
                empty_ref = (count  == 0)? 1 : 0;
				//FIFO__almostfull
                almostfull_ref = (count  == FIFO_DEPTH-1)? 1 : 0;
				//FIFO__almostempty
                almostempty_ref = (count  == 1)? 1 : 0;
    endfunction 

 function void report_phase(uvm_phase phase);
            super.report_phase(phase);
            `uvm_info("report_phase", $sformatf("correct_count = %d", correct_count), UVM_LOW);
            `uvm_info("report_phase", $sformatf("error_count = %d", error_count), UVM_LOW);
endfunction
endclass 
endpackage