package FIFO_sequence_item_pkg;
import shared_pkg::*;
import uvm_pkg::*;
`include "uvm_macros.svh"
class FIFO_sequence_item extends uvm_sequence_item;
    // register the class FIFO_sequence_item to the factory
    `uvm_object_utils(FIFO_sequence_item)
    // Desgin input ports
    rand bit [FIFO_WIDTH-1:0] data_in;
    rand bit rst_n, wr_en, rd_en;
    // Desgin output ports
    logic [FIFO_WIDTH-1:0] data_out;
    logic full, empty, almostfull, almostempty,underflow,wr_ack,overflow;
    
    int RD_EN_ON_DIST=30;
    int WR_EN_ON_DIST=70;


    // constructor
    function new(string name = "FIFO_sequence_item");
        super.new(name);
    endfunction
    // use built in convert2string function
    function string convert2string();
        return $sformatf("%s,rst_n=%b,wr_en=%b,data_in=%d,rd_en=%b,full=%b,empty=%b,almostfull=%b,
                          almostempty=%b,underflow=%b,wr_ack=%b,overflow=%b,data_out=%d",super.convert2string(),
                         rst_n,wr_en,data_in,rd_en,full,empty,almostfull,almostempty,underflow,wr_ack,overflow,
                         data_out);
    endfunction
    // create convert2string_stimlus function
    function string convert2string_stimlus();
        return $sformatf("%s,rst_n=%b,wr_en=%b,data_in=%d,rd_en=%b",super.convert2string(),rst_n,wr_en,data_in,rd_en);
    endfunction
    // write constraint
    constraint write_c{
        //FIFO_Rest
        rst_n dist{0:/2,1:/98};
        //FIFO_Write
        wr_en dist{1:/WR_EN_ON_DIST,0:/(100-WR_EN_ON_DIST)};
    }
    // read constraint
    constraint read_c{
        //FIFO_Rest
        rst_n dist{0:/2,1:/98};
        //FIFO_Read
        rd_en dist{1:/RD_EN_ON_DIST,0:/(100-RD_EN_ON_DIST)};
    }

endclass    
endpackage