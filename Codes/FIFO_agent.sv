package FIFO_agent_pkg;
import uvm_pkg::*;
import FIFO_config_pkg::*;
import FIFO_sequencer_pkg::*;
import FIFO_driver_pkg::*;
import FIFO_monitor_pkg::*;
import FIFO_sequence_item_pkg::*;

`include "uvm_macros.svh"
class FIFO_agent extends uvm_agent;
 // register FIFO_agent class to the factory
`uvm_component_utils(FIFO_agent)
// create handels
FIFO_sequencer sqr;
FIFO_driver drv;
FIFO_monitor mon;
FIFO_config FIFO_cfg;
uvm_analysis_port #(FIFO_sequence_item) agt_ap;

// constructor
function new(string name = "FIFO_agent",uvm_component parent = null);
  super.new(name,parent);
endfunction
// build phase 
function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    if(!uvm_config_db #(FIFO_config)::get(this,"","CFG",FIFO_cfg))begin
        `uvm_fatal("build_phase","Error in build phase during configuration");
    end
    sqr = FIFO_sequencer::type_id::create("sqr",this);
    drv = FIFO_driver::type_id::create("drv",this);
    mon = FIFO_monitor::type_id::create("mon",this);
    agt_ap = new("agt_ap",this);
    
endfunction
// connect phase 
function void connect_phase(uvm_phase phase);
    super.connect_phase(phase);
    drv.seq_item_port.connect(sqr.seq_item_export);
    drv.FIFO_vif = FIFO_cfg.FIFO_vif;
    mon.FIFO_vif = FIFO_cfg.FIFO_vif;
    mon.mon_ap.connect(agt_ap);
endfunction
endclass   
endpackage