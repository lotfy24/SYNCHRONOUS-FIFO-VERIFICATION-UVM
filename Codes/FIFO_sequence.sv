package FIFO_sequence_pkg;
import FIFO_sequence_item_pkg::*;
import uvm_pkg::*;
`include "uvm_macros.svh"
// reset_sequence
// FIFO_1
class FIFO_reset_sequence extends uvm_sequence #(FIFO_sequence_item);
// register FIFO_reset_sequence class to the factory
`uvm_object_utils(FIFO_reset_sequence)
// create a handel form FIFO_sequence_item class
FIFO_sequence_item seq_item;
// constructor
function new(string name ="FIFO_reset_sequence");
    super.new(name);
endfunction
// body task
task body();
        // create object from FIFO_sequence_item class
        seq_item = FIFO_sequence_item::type_id::create("seq_item");
        start_item(seq_item);
        seq_item.rst_n = 0;
        seq_item.data_in =0;
        seq_item.wr_en =0;
        seq_item.rd_en =0;
        finish_item(seq_item);
endtask
endclass

// write_only_sequence
// FIFO_2
class FIFO_write_only_sequence extends uvm_sequence #(FIFO_sequence_item);
// register FIFO_write_only_sequence class to the factory
`uvm_object_utils(FIFO_write_only_sequence)
// create a handel form FIFO_sequence_item class
FIFO_sequence_item seq_item;
// constructor
function new(string name ="FIFO_write_only_sequence");
    super.new(name);
endfunction
// body task
task body();
    // create object from FIFO_sequence_item class
    seq_item = FIFO_sequence_item::type_id::create("seq_item");
    repeat(10)begin
        start_item(seq_item);                               
        seq_item.constraint_mode(0);                        // disable all constraints
        seq_item.write_c.constraint_mode(1);               // enable write constraint
        assert(seq_item.randomize());
        finish_item(seq_item);
    end   
endtask
endclass

// read_only_sequence
// FIFO_3
class FIFO_read_only_sequence extends uvm_sequence #(FIFO_sequence_item);
// register FIFO_read_only_sequence class to the factory
`uvm_object_utils(FIFO_read_only_sequence)
// create a handel form FIFO_sequence_item class
FIFO_sequence_item seq_item;
// constructor
function new(string name ="FIFO_read_only_sequence");
    super.new(name);
endfunction
// body task
task body();
    // create object from FIFO_sequence_item class
    seq_item = FIFO_sequence_item::type_id::create("seq_item");
    repeat(10)begin
        start_item(seq_item);       
        seq_item.constraint_mode(0);                        // disable all constraints
        seq_item.read_c.constraint_mode(1);                // enable read constraint 
        assert(seq_item.randomize());
        finish_item(seq_item);
    end   
endtask
endclass

// write_read_sequence
// FIFO_4
class FIFO_write_read_sequence extends uvm_sequence #(FIFO_sequence_item);
// register FIFO_write_read_sequence class to the factory
`uvm_object_utils(FIFO_write_read_sequence)
// create a handel form FIFO_sequence_item class
FIFO_sequence_item seq_item;
// constructor
function new(string name ="FIFO_write_read_sequence");
    super.new(name);
endfunction
// body task
task body();
    // create object from FIFO_sequence_item class
    seq_item = FIFO_sequence_item::type_id::create("seq_item");
    repeat(10000)begin
        start_item(seq_item);
        seq_item.constraint_mode(1);            // enable all constraints
        assert(seq_item.randomize());
        finish_item(seq_item);
    end   
endtask
endclass
endpackage
