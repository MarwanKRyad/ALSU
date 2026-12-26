import uvm_pkg::*;
import alsu_test_pack::*;

`include "uvm_macros.svh";
module top ();
bit clk;

initial
begin	
clk=0;
forever 
#1 clk=~clk;
end

the_interface inter(clk);
ALSU DUT(inter);
bind DUT ALSU_assertion #(.INPUT_PRIORITY(INPUT_PRIORITY), .FULL_ADDER(FULL_ADDER)) SVA (inter);

initial 
begin
uvm_config_db#(virtual the_interface)::set(null, "uvm_test_top", "interface", inter);
run_test("alsu_test");	
end



endmodule 


