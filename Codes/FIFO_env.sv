package FIFO_env_pkg;
import FIFO_driver_pkg::*;
import FIFO_scoreboard_pkg::*;
import FIFO_agent_pkg::*;
import FIFO_coverage_pkg::*;
import uvm_pkg::*;
`include "uvm_macros.svh"
class FIFO_env extends uvm_env;
 // register FIFO_env class to the factory
`uvm_component_utils(FIFO_env)
// create handels
FIFO_agent agt;
FIFO_scoreboard sb;
FIFO_coverage cov;
// constructor
function new(string name = "FIFO_env",uvm_component parent = null);
  super.new(name,parent);
endfunction
// Build the driver in the build phase
function void build_phase(uvm_phase phase);
  super.build_phase(phase);
  agt = FIFO_agent::type_id::create("agt",this);
  sb = FIFO_scoreboard::type_id::create("sb",this);
  cov = FIFO_coverage::type_id::create("cov",this);
endfunction
function void connect_phase(uvm_phase phase);
  super.build_phase(phase);
  agt.agt_ap.connect(sb.sb_export);
  agt.agt_ap.connect(cov.cov_export);
endfunction
endclass
endpackage