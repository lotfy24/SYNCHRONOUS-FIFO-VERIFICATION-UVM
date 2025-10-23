onerror {resume}
quietly WaveActivateNextPane {} 0
add wave -noupdate -divider {Input ports}
add wave -noupdate /FIFO_TOP/f_if/clk
add wave -noupdate /FIFO_TOP/f_if/data_in
add wave -noupdate /FIFO_TOP/f_if/wr_en
add wave -noupdate /FIFO_TOP/f_if/rd_en
add wave -noupdate /FIFO_TOP/f_if/rst_n
add wave -noupdate -divider {Output Ports}
add wave -noupdate /FIFO_TOP/f_if/data_out
add wave -noupdate /FIFO_TOP/f_if/full
add wave -noupdate /FIFO_TOP/f_if/empty
add wave -noupdate /FIFO_TOP/f_if/almostfull
add wave -noupdate /FIFO_TOP/f_if/almostempty
add wave -noupdate /FIFO_TOP/f_if/underflow
add wave -noupdate /FIFO_TOP/f_if/wr_ack
add wave -noupdate /FIFO_TOP/f_if/overflow
add wave -noupdate -divider {Internal signals}
add wave -noupdate /FIFO_TOP/DUT/wr_ptr
add wave -noupdate /FIFO_TOP/DUT/rd_ptr
add wave -noupdate /FIFO_TOP/DUT/count
add wave -noupdate /FIFO_TOP/DUT/mem
add wave -noupdate -divider {Correct & Error counters}
add wave -noupdate /shared_pkg::correct_count
add wave -noupdate /shared_pkg::error_count
add wave -noupdate -divider Assertions
add wave -noupdate /FIFO_TOP/reset_wr_ptr
add wave -noupdate /FIFO_TOP/reset_rd_ptr
add wave -noupdate /FIFO_TOP/reset_count
add wave -noupdate /FIFO_TOP/reset_full
add wave -noupdate /FIFO_TOP/reset_empty
add wave -noupdate /FIFO_TOP/reset_almostfull
add wave -noupdate /FIFO_TOP/reset_almostempty
add wave -noupdate /FIFO_TOP/DUT/Empty_Flag_Assertion
add wave -noupdate /FIFO_TOP/DUT/Full_Flag_Assertion
add wave -noupdate /FIFO_TOP/DUT/Almost_Full_Condition
add wave -noupdate /FIFO_TOP/DUT/Almost_Empty_Condition
add wave -noupdate /FIFO_TOP/DUT/Write_Acknowledge
add wave -noupdate /FIFO_TOP/DUT/Overflow_Detection
add wave -noupdate /FIFO_TOP/DUT/Underflow_Detection
add wave -noupdate /FIFO_TOP/DUT/write_high_read_full_low
add wave -noupdate /FIFO_TOP/DUT/read_high_write_empty_low
add wave -noupdate /FIFO_TOP/DUT/read__write_full_high
add wave -noupdate /FIFO_TOP/DUT/read__write_empty_high
add wave -noupdate /FIFO_TOP/DUT/normal_operation
add wave -noupdate /FIFO_TOP/DUT/wr_ptr_wrap
add wave -noupdate /FIFO_TOP/DUT/rd_ptr_wrap
add wave -noupdate /FIFO_TOP/DUT/counter_wrap
add wave -noupdate /FIFO_TOP/DUT/wr_ptr_threshold
add wave -noupdate /FIFO_TOP/DUT/rd_ptr_threshold
add wave -noupdate /FIFO_TOP/DUT/counter_threshold
TreeUpdate [SetDefaultTree]
WaveRestoreCursors {{Cursor 1} {460 ns} 0}
quietly wave cursor active 1
configure wave -namecolwidth 150
configure wave -valuecolwidth 100
configure wave -justifyvalue left
configure wave -signalnamewidth 1
configure wave -snapdistance 10
configure wave -datasetprefix 0
configure wave -rowmargin 4
configure wave -childrowmargin 2
configure wave -gridoffset 0
configure wave -gridperiod 1
configure wave -griddelta 40
configure wave -timeline 0
configure wave -timelineunits ns
update
WaveRestoreZoom {437 ns} {548 ns}
