package reset_seq_pkg;
import shared_pkg::*;
import seq_item_pkg::*;
import uvm_pkg::*;
`include "uvm_macros.svh";
	class reset_seq extends uvm_sequence #(seq_item);
		`uvm_object_utils(reset_seq);
		seq_item reset_seq_item;

		function new (string name="reset_seq");
			super.new(name);
		endfunction

		task body;
			reset_seq_item=seq_item::type_id::create("reset_seq_item");
			start_item(reset_seq_item);
			reset_seq_item.rst=1;
			reset_seq_item.A=1;
			reset_seq_item.B=2;
			reset_seq_item.cin=1;
			reset_seq_item.opcode=ADD;
			reset_seq_item.bypass_A=1;
			reset_seq_item.bypass_B=1;
			reset_seq_item.red_op_A=1;
			reset_seq_item.red_op_B=1;
			reset_seq_item.direction=1;
			reset_seq_item.serial_in=0;
			finish_item(reset_seq_item);

		endtask 
	endclass 
endpackage 