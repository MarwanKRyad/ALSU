interface the_interface (clk);
	import shared_pkg::*;
	
	input clk;
	logic  cin,serial_in, red_op_A, red_op_B,bypass_A, bypass_B, rst,direction;
	opcode_e opcode;
	logic signed [2:0] A, B;
	logic signed [5:0] out;
	logic  [15:0] leds ;
	modport DUT(input clk,cin,serial_in, red_op_A, red_op_B,bypass_A, bypass_B, rst,direction,opcode,A, B,output out,leds);
endinterface 
