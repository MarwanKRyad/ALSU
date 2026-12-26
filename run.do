vlib work
vlog -f src_files.list +cover -covercells
vsim -voptargs=+acc work.top -assertdebug -cover

# Let wildcards match assertions
foreach type {Assertion ImmediateAssert Cover} {
    set WildcardFilter [lsearch -not -all -inline $WildcardFilter $type]
}

add wave /top/inter/*
add wave /top/DUT/*
add wave /top/DUT/SVA/*
coverage save ALSU.ucdb -onexit
run -all