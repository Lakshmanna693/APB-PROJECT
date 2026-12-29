if {![info exists env(UVM_HOME)]} {
  puts stderr "Set UVM_HOME to a UVM source directory before compiling."
  quit -code 2
}
if {$argc > 0} {
  set test_name [lindex $argv 0]
} else {
  set test_name "apb_test"
}
if {![file exists work]} { vlib work }
vlog -sv +incdir+$env(UVM_HOME)/src +incdir+tb tb/apb_interface.sv
vlog -sv +incdir+$env(UVM_HOME)/src +incdir+tb rtl/apb_slave_design.sv
vlog -sv +incdir+$env(UVM_HOME)/src +incdir+tb tb/apb_uvm_pkg.sv
vlog -sv +incdir+$env(UVM_HOME)/src +incdir+tb tb/apb_top.sv
vsim -c -coverage work.apb_top +UVM_TESTNAME=$test_name
run -all
coverage save coverage.ucdb
quit -f
