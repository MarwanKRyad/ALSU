package alsu_config_pack;
import uvm_pkg::*;
`include "uvm_macros.svh";
	class alsu_config extends uvm_object;
		`uvm_object_utils(alsu_config);
		virtual the_interface alsu_virtual;
		function new (string name="alsu_config");
			super.new(name);
		endfunction 
	endclass 
	
endpackage 