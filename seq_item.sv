package seq_item_pkg;
import uvm_pkg::*;
import shared_pkg::*;
`include "uvm_macros.svh";
	parameter Max_pos_value = 3;
	parameter Max_neg_value = -4;

	class seq_item extends  uvm_sequence_item;
		`uvm_object_utils(seq_item);

	rand logic  cin,serial_in, red_op_A, red_op_B,bypass_A, bypass_B, rst,direction;
	rand opcode_e opcode;
	rand logic signed [2:0] A, B;
	logic signed [5:0] out;
	logic  [15:0] leds ;
	function new (string name="seq_item");
			super.new(name);
		endfunction 

	function string covert2string();
		return $sformatf("%s cin=0b%0b , serial_in=0b%0b , red_op_A=0b%0b , red_op_B=0b%0b ,bypass_A=0b%0b , bypass_B=0b%0b , rst=0b%0b, direction=0b%0b,opcode=0b%0b,A=0b%0b,B=0b%0b,out=0b%0b,leds=0b%0b",super.convert2string(),cin,serial_in, red_op_A, red_op_B,bypass_A, bypass_B, rst,direction,opcode,A, B,out,leds );
	endfunction 

	function string covert2string_stimuluts();
		return $sformatf("cin=0b%0b , serial_in=0b%0b , red_op_A=0b%0b , red_op_B=0b%0b ,bypass_A=0b%0b , bypass_B=0b%0b , rst=0b%0b,direction=0b%0b,opcode=0b%0b,A=0b%0b,B=0b%0b",cin,serial_in, red_op_A, red_op_B,bypass_A, bypass_B, rst,direction,opcode,A, B );
	endfunction 


	/*............................................................  constraints ......................................................................*/

	constraint res_const {rst dist {0:/95,1:/5};}
	constraint A_B_const {
		if(opcode==ADD||opcode==MULT ) {
		A dist {Max_pos_value:/20,Max_neg_value:/20,0:/20,[-3:-1]:/24,[1:2]:/16};
		B dist {Max_pos_value:/20,Max_neg_value:/20,0:/20,[-3:-1]:/24,[1:2]:/16};
		}
	}
	
	constraint bypass_A_B_const {
		bypass_A dist {1:/20,0:/80};
		bypass_B dist {1:/20,0:/80};	
	}

	constraint red_op_A_B_const {
		if(opcode!=OR && opcode!=XOR ) {
		red_op_A dist {1:/20,0:/80};
		red_op_B dist {1:/20,0:/80};
		}
	}
	
	constraint invalid_const {opcode dist {[OR:ROTATE]:/80,[INVALID_6:INVALID_7]:/20};}





	
	endclass 
endpackage 