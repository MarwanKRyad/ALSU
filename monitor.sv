package monitor_pkg;
import uvm_pkg::*;
import seq_item_pkg::*;
`include "uvm_macros.svh";
	class monitor extends uvm_monitor;
		`uvm_component_utils(monitor);
		virtual the_interface mon_vif;
		seq_item mon_seq;
		uvm_analysis_port #(seq_item) mon_port;

		function new (string name="monitor",uvm_component parent=null);
			super.new(name,parent);
		endfunction

		function void build_phase(uvm_phase phase );
		super.build_phase(phase);
		mon_port=new("mon_port",this);
		mon_seq=seq_item::type_id::create("mon_seq");
		endfunction 
		
		task run_phase(uvm_phase phase );
			super.run_phase(phase);
			
			forever begin
			mon_seq=seq_item::type_id::create("mon_seq");
			@(negedge (mon_vif.clk));

			mon_seq.A=mon_vif.A;
			mon_seq.B=mon_vif.B;
			mon_seq.cin=mon_vif.cin;
			mon_seq.serial_in=mon_vif.serial_in;
			mon_seq.red_op_A=mon_vif.red_op_A; 
			mon_seq.red_op_B=mon_vif.red_op_B; 
			mon_seq.opcode=mon_vif.opcode;
			mon_seq.bypass_A=mon_vif.bypass_A;
			mon_seq.bypass_B=mon_vif.bypass_B;
			mon_seq.direction=mon_vif.direction;
			
			mon_port.write(mon_seq);

			end
			
		endtask

	endclass 
endpackage 