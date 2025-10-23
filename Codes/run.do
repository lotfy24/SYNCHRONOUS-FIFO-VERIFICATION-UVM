vlib work   
vlog -f src_files.list +define+SIM  +cover -covercells
vsim -coverage -voptargs=+acc work.FIFO_TOP -cover 
do wave.do
coverage save FIFO_Coverage.ucdb -onexit
run -all

quit -sim
# Code Coverage Report 
vcover report FIFO_Coverage.ucdb \-codeAll -details -annotate -output code_coverage_report.txt

#Assertion Coverage Report
vcover report FIFO_Coverage.ucdb \-assert -details -annotate -output assertion_coverage_report.txt

#Functional Coverage Report
vcover report FIFO_Coverage.ucdb \-cvg -details -annotate -output functional_coverage_report.txt
