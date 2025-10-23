package FIFO_test_pkg;
import FIFO_env_pkg::*;
import FIFO_config_pkg::*;
import FIFO_agent_pkg::*;
import FIFO_sequencer_pkg::*;
import FIFO_sequence_pkg::*;
import uvm_pkg::*;
 `include "uvm_macros.svh"
 class FIFO_test extends uvm_test;
 // register FIFO_test class to the factory
`uvm_component_utils(FIFO_test);
// create handels
FIFO_config FIFO_cfg;
FIFO_reset_sequence reset_sequence;
FIFO_write_only_sequence write_only_sequence;
FIFO_read_only_sequence read_only_sequence;
FIFO_write_read_sequence write_read_sequence;
FIFO_env env;
virtual FIFO_if FIFO_vif;
// constructor
function new(string name = "FIFO_test", uvm_component parent = null);
    super.new(name,parent);
endfunction
// build phase 
function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    env = FIFO_env::type_id::create("env",this);
    reset_sequence      = FIFO_reset_sequence::type_id::create("reset_sequence",this);
    write_only_sequence = FIFO_write_only_sequence::type_id::create("write_only_sequence",this);
    read_only_sequence  = FIFO_read_only_sequence::type_id::create("read_only_sequence",this);
    write_read_sequence = FIFO_write_read_sequence::type_id::create("write_read_sequence",this);
    FIFO_cfg            = FIFO_config::type_id::create("FIFO_cfg",this);

    if(!uvm_config_db#(virtual FIFO_if)::get(this,"","FIFO_if",FIFO_cfg.FIFO_vif))begin
      `uvm_fatal("build_phase","Error in build phase");
    end
    uvm_config_db#(FIFO_config)::set(this,"*","CFG",FIFO_cfg);
endfunction
// run phase 
task run_phase(uvm_phase phase);
    super.run_phase(phase);
    phase.raise_objection(this);

    `uvm_info("run_phase","reset generation start",UVM_MEDIUM)
      reset_sequence.start(env.agt.sqr);
    `uvm_info("run_phase","reset deasserted",UVM_MEDIUM)

    `uvm_info("run_phase","WRITE generation start",UVM_MEDIUM)
      write_only_sequence.start(env.agt.sqr);
    `uvm_info("run_phase","WRITE generation END",UVM_MEDIUM)

    `uvm_info("run_phase","READ generation start",UVM_MEDIUM)
      read_only_sequence.start(env.agt.sqr);
    `uvm_info("run_phase","READ generation end",UVM_MEDIUM)

    `uvm_info("run_phase","READ AND WRITE generation start",UVM_MEDIUM)
      write_read_sequence.start(env.agt.sqr);
    `uvm_info("run_phase","READ AND WRITE generation end",UVM_MEDIUM)

    phase.drop_objection(this);
endtask
 endclass   
endpackage