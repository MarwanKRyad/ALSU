package alsu_test_pack;
import uvm_pkg::*;
import alsu_env_pack::*;
import alsu_config_pack::*;
import main_seq_pkg::*;
import reset_seq_pkg::*;


`include "uvm_macros.svh";
	class alsu_test extends uvm_test;
		`uvm_component_utils(alsu_test);
		alsu_env env;
		alsu_config alsu_object;
		main_seq my_main_seq;
		reset_seq my_reset_seq;

		function new (string name="alsu_test",uvm_component parent=null);
			super.new(name,parent);
		endfunction

		function void build_phase(uvm_phase phase);
		 	super.build_phase(phase);
		 	env=alsu_env::type_id::create("env",this);
			alsu_object=alsu_config::type_id::create("alsu_object");
			my_main_seq=main_seq::type_id::create("my_main_seq");
			my_reset_seq=reset_seq::type_id::create("my_reset_seq");
			if(!(uvm_config_db#(virtual the_interface)::get(this, "", "interface", alsu_object.alsu_virtual)))
			`uvm_fatal("build_phase","test failed to get config object")
			uvm_config_db#(alsu_config)::set(this, "*", "CFG",alsu_object );

		 endfunction 

		 task run_phase(uvm_phase phase);
		 	super.run_phase(phase);
		 	phase.raise_objection(this);
		 	`uvm_info("run_phase","reset_seq started",UVM_MEDIUM);
			my_reset_seq.start(env.agent_env.sequencer_comp);
			`uvm_info("run_phase","reset_seq ended",UVM_MEDIUM);
			
			`uvm_info("run_phase","maint_seq started",UVM_MEDIUM);
			my_main_seq.start(env.agent_env.sequencer_comp);
			`uvm_info("run_phase","main_seq ended",UVM_MEDIUM);
		 	
		 	phase.drop_objection(this);
		 endtask

	endclass 
endpackage 
