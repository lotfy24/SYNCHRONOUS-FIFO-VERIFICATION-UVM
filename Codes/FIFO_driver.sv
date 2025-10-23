package FIFO_driver_pkg;
import FIFO_config_pkg::*;
import uvm_pkg::*;
import FIFO_sequence_item_pkg::*;
`include "uvm_macros.svh"

class FIFO_driver extends uvm_driver #(FIFO_sequence_item);
 // register FIFO_driver class to the factory
`uvm_component_utils(FIFO_driver)
// create handels
virtual FIFO_if FIFO_vif;
FIFO_sequence_item seq_item;
// constructor
function new(string name = "FIFO_driver", uvm_component parent = null);
    super.new(name,parent);
endfunction

//run phase
task run_phase(uvm_phase phase);
super.run_phase(phase);
forever begin
    seq_item =FIFO_sequence_item::type_id::create("seq_item");
    seq_item_port.get_next_item(seq_item);

    FIFO_vif.rst_n     = seq_item.rst_n;
    FIFO_vif.wr_en     = seq_item.wr_en;
    FIFO_vif.rd_en     = seq_item.rd_en;
    FIFO_vif.data_in   = seq_item.data_in;
    
    @(negedge FIFO_vif.clk);
    seq_item_port.item_done();
    `uvm_info("run_phase",seq_item.convert2string_stimlus(),UVM_HIGH)
end
endtask
endclass
endpackage
