package FIFO_coverage_pkg;
import uvm_pkg::*;
import shared_pkg::*;
import FIFO_sequence_item_pkg::*;
`include "uvm_macros.svh"
class FIFO_coverage extends uvm_component;

`uvm_component_utils(FIFO_coverage) 
uvm_analysis_export #(FIFO_sequence_item) cov_export;
uvm_tlm_analysis_fifo #(FIFO_sequence_item) cov_fifo;
FIFO_sequence_item seq_item_cov;

covergroup FIFO_cvr_gp;
        // coverpoints
        wr_en_cp:       coverpoint seq_item_cov.wr_en;
        rd_en_cp:       coverpoint seq_item_cov.rd_en;
        wr_ack_cp:      coverpoint seq_item_cov.wr_ack;
        overflow_cp:    coverpoint seq_item_cov.overflow;
        full_cp:        coverpoint seq_item_cov.full;
        empty_cp:       coverpoint seq_item_cov.empty;
        almostfull_cp:  coverpoint seq_item_cov.almostfull;
        almostempty_cp: coverpoint seq_item_cov.almostempty;
        underflow_cp:   coverpoint seq_item_cov.underflow;
        // cross coverage
        //FIFO_Write_acknowledge
        cross wr_en_cp,rd_en_cp,wr_ack_cp{
                ignore_bins wr_en_low_wr_ack_high_1 = binsof(wr_en_cp) intersect{0} && binsof(rd_en_cp) intersect{1} && binsof(wr_ack_cp) intersect{1};
                ignore_bins wr_en_low_wr_ack_high_2 = binsof(wr_en_cp) intersect{0} && binsof(rd_en_cp) intersect{0} && binsof(wr_ack_cp) intersect{1};
        }
        //FIFO_Overflow
        cross wr_en_cp,rd_en_cp,overflow_cp{
                ignore_bins wr_en_low_overflow_high_1 = binsof(wr_en_cp) intersect{0} && binsof(rd_en_cp) intersect{1} && binsof(overflow_cp) intersect{1};
                ignore_bins wr_en_low_overflow_high_2 = binsof(wr_en_cp) intersect{0} && binsof(rd_en_cp) intersect{0} && binsof(overflow_cp) intersect{1};
        }
        //FIFO_Underflow
        cross wr_en_cp,rd_en_cp,underflow_cp{
                ignore_bins rd_en_low_underflow_high_1 = binsof(wr_en_cp) intersect{1} && binsof(rd_en_cp) intersect{0} && binsof(underflow_cp) intersect{1};
                ignore_bins rd_en_low_underflow_high_2 = binsof(wr_en_cp) intersect{0} && binsof(rd_en_cp) intersect{0} && binsof(underflow_cp) intersect{1};
        }
        //FIFO_Full
        cross wr_en_cp,rd_en_cp,full_cp{
                ignore_bins wr_en_high_rd_en_high_full_high = binsof(wr_en_cp) intersect{1} && binsof(rd_en_cp) intersect{1} && binsof(full_cp) intersect{1};
                ignore_bins wr_en_low_rd_en_high_full_high  = binsof(wr_en_cp) intersect{0} && binsof(rd_en_cp) intersect{1} && binsof(full_cp) intersect{1};
        }
        //FIFO_Empty
        empty_with_read_and_write:cross wr_en_cp,rd_en_cp,empty_cp;
        //FIFO_almostfull
        almost_full_with_read_and_write:cross wr_en_cp,rd_en_cp,almostfull_cp;
        //FIFO_almostempty
        almostempty_with_read_and_write:cross wr_en_cp,rd_en_cp,almostempty_cp;
    endgroup

function new(string name = "FIFO_coverage", uvm_component parent = null);
    super.new(name,parent);
    FIFO_cvr_gp = new();
endfunction
// Build phase
function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    cov_export = new("cov_export",this);
    cov_fifo = new("cov_fifo",this);
endfunction
// connect phase
function void connect_phase(uvm_phase phase);
    super.connect_phase(phase);
    cov_export.connect(cov_fifo.analysis_export);
endfunction
// run phase
task run_phase(uvm_phase phase);
    super.run_phase(phase);
    forever begin
        cov_fifo.get(seq_item_cov);
        FIFO_cvr_gp.sample();
    end

endtask

endclass
endpackage