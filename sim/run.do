if {![info exists TEST]} {
    set TEST apb_test
}

set LOG_FILE [format "%s.log" $TEST]

vsim -suppress 12110 work.tb_top +UVM_TESTNAME=$TEST -l $LOG_FILE
run -all
quit -f

