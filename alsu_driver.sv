package alsu_driver_pack;
import uvm_pkg::*;
`include "uvm_macros.svh";
import alsu_config_pack::*;
import seq_item_pkg::*;

	class alsu_driver extends uvm_driver #(seq_item);
		`uvm_component_utils(alsu_driver);
		seq_item my_seq_item;

		virtual the_interface alsu_driver;

		function new (string name="alsu_driver",uvm_component parent=null );
			super.new(name,parent);
		endfunction 


	

		task run_phase(uvm_phase phase );
			super.run_phase(phase);
			my_seq_item=seq_item::type_id::create("my_seq_item");
			forever begin
			seq_item_port.get_next_item(my_seq_item);
			alsu_driver.rst=my_seq_item.rst;
			alsu_driver.A=my_seq_item.A;
			alsu_driver.B=my_seq_item.B;
			alsu_driver.cin=my_seq_item.cin;
			alsu_driver.serial_in=my_seq_item.serial_in;
			alsu_driver.red_op_A=my_seq_item.red_op_A; 
			alsu_driver.red_op_B=my_seq_item.red_op_B; 
			alsu_driver.opcode=my_seq_item.opcode;
			alsu_driver.bypass_A=my_seq_item.bypass_A;
			alsu_driver.bypass_B=my_seq_item.bypass_B;
			alsu_driver.direction=my_seq_item.direction;
			@(negedge (alsu_driver.clk));
			seq_item_port.item_done();
			end
		endtask

	endclass 
	
endpackage 