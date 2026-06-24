if {[file exists work]} {
    vdel -lib work -all
}

vlib work
vmap work work

vlog -sv -mfcu +acc -suppress 12110 \
    +incdir+.. \
    ../apb_slave.sv \
    ../tb_top.sv

