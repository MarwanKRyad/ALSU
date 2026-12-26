package alsu_env_pack;
import uvm_pkg::*;
`include "uvm_macros.svh";
import agent_pkg::*;
import coverage_pkg::*;


	class alsu_env extends uvm_env;
		`uvm_component_utils(alsu_env);
		coverage coverage_env;
		agent agent_env;
		function new (string name="alsu_env",uvm_component parent=null);
			super.new(name,parent);
		endfunction

		function void build_phase(uvm_phase phase );
		super.build_phase(phase);
		agent_env=agent::type_id::create("agent_env",this);
		coverage_env=coverage::type_id::create("coverage_env",this);
		endfunction 

		function void connect_phase(uvm_phase phase);
			super.connect_phase(phase);
			agent_env.agent_port.connect(coverage_env.coverage_export);
		endfunction 
	endclass 
endpackage 