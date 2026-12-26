package coverage_pkg;
import uvm_pkg::*;
import seq_item_pkg::*;
import shared_pkg::*;

`include "uvm_macros.svh";
	class coverage extends  uvm_component;
		`uvm_component_utils(coverage);
		uvm_analysis_export #(seq_item) coverage_export;
		uvm_tlm_analysis_fifo #(seq_item) coverage_fifo;
		seq_item cov_seq_item;

	covergroup cov_group;
		
	A:coverpoint cov_seq_item.A
	{
	bins Bins_0={0};
	bins Bins_max={Max_pos_value}; //011
	bins Bins_min={Max_neg_value}; //100
	bins Bins_one_1[]={3'sb001,3'sb010,3'sb100};
	bins Bins_two_1[]={3'sb101,3'sb011,3'sb110};
	bins Bins_all_ones={3'sb111};
	}	
	B:coverpoint cov_seq_item.B
	{
	bins Bins_0={0};
	bins Bins_max={Max_pos_value}; //011
	bins Bins_min={Max_neg_value}; //100
	bins Bins_one_1[]={3'sb001,3'sb010,3'sb100};
	bins Bins_two_1[]={3'sb101,3'sb011,3'sb110};
	bins Bins_all_ones={3'sb111};
	}

	ALU_cp: coverpoint cov_seq_item.opcode
	{
	bins Bins_shift={SHIFT};
	bins Bins_rotate={ROTATE};
	bins Bins_add={ADD};
	bins Bins_mult={MULT};
	bins Bins_bitwise[2]={OR,XOR};
	bins Bins_invalid[2]={INVALID_6,INVALID_7};
	}

	c_in:coverpoint cov_seq_item.cin
	{
		bins cin_0={0};
		bins cin_1={1};
	}


	serial_in:coverpoint cov_seq_item.serial_in
	{
		bins shift_in_0={0};
		bins shift_in_1={1};
	}


	direction:coverpoint cov_seq_item.direction
	{
		bins direction_0={0};
		bins direction_1={1};
	}


	red_op_A:coverpoint cov_seq_item.red_op_A
	{
		bins red_op_A_0={1'b0};
		bins red_op_A_1={1'b1};
	}


	red_op_B:coverpoint cov_seq_item.red_op_B
	{
		bins red_op_B_0={1'b0};
		bins red_op_B_1={1'b1};
	}

	bypass_A:coverpoint cov_seq_item.bypass_A
	{
		bins bypass_A_0={1'b0};
		bins bypass_A_1={1'b1};
	}

	bypass_B:coverpoint cov_seq_item.bypass_B
	{
		bins bypass_B_0={1'b0};
		bins bypass_B_1={1'b1};
	}
	cross_or_xor_a: cross A,ALU_cp,red_op_A iff (!cov_seq_item.bypass_A && !cov_seq_item.bypass_B)
	{
		ignore_bins ignore_op=!binsof(ALU_cp.Bins_bitwise);
		ignore_bins ignore_red_a=binsof(red_op_A.red_op_A_0);
	}

	cross_or_xor_b: cross B,ALU_cp,red_op_B iff (!cov_seq_item.bypass_A && !cov_seq_item.bypass_B)
	{
		ignore_bins ignore_op=!binsof(ALU_cp.Bins_bitwise); 
		ignore_bins ignore_red_b=binsof(red_op_B.red_op_B_0);

	}

	cross_or_xor_a_b: cross A,B,ALU_cp,red_op_A,red_op_B iff (!cov_seq_item.bypass_A && !cov_seq_item.bypass_B)
	{
		ignore_bins ignore_op=!binsof(ALU_cp.Bins_bitwise); 
		ignore_bins ignore_red_a=binsof(red_op_A.red_op_A_1);
		ignore_bins ignore_red_b=binsof(red_op_B.red_op_B_1);

	}

	cross_add: cross A,B,ALU_cp,c_in iff (!cov_seq_item.bypass_A && !cov_seq_item.bypass_B && !cov_seq_item.red_op_A && !cov_seq_item.red_op_B)
	{
		ignore_bins ignore_op=!binsof(ALU_cp.Bins_add);
		ignore_bins ignore_a=!binsof(A.Bins_0) && !binsof(A.Bins_max) && !binsof(A.Bins_min);
		ignore_bins ignore_b=!binsof(B.Bins_0) && !binsof(B.Bins_max) && !binsof(B.Bins_min);
	}

	cross_mult: cross A,B,ALU_cp iff (!cov_seq_item.bypass_A && !cov_seq_item.bypass_B && !cov_seq_item.red_op_A && !cov_seq_item.red_op_B)
	{
		ignore_bins ignore_op=!binsof(ALU_cp.Bins_mult);
		ignore_bins ignore_a=!binsof(A.Bins_0) && !binsof(A.Bins_max) && !binsof(A.Bins_min);
		ignore_bins ignore_b=!binsof(B.Bins_0) && !binsof(B.Bins_max) && !binsof(B.Bins_min);
	}

	cross_shift: cross ALU_cp,direction,serial_in iff (!cov_seq_item.bypass_A && !cov_seq_item.bypass_B && !cov_seq_item.red_op_A && !cov_seq_item.red_op_B)
	{
		ignore_bins ignore_op=!binsof(ALU_cp.Bins_shift);
	}

	cross_rotate: cross ALU_cp,direction iff (!cov_seq_item.bypass_A && !cov_seq_item.bypass_B && !cov_seq_item.red_op_A && !cov_seq_item.red_op_B)
	{
		ignore_bins ignore_op=!binsof(ALU_cp.Bins_rotate);
	}

    cross_bypass: cross ALU_cp,bypass_A,bypass_B 
	{
		ignore_bins ignore_bypass=binsof(bypass_A.bypass_A_0) && binsof(bypass_B.bypass_B_0) ;
	}

	cross_invalid_red: cross ALU_cp,red_op_A,red_op_B iff (!cov_seq_item.bypass_A && !cov_seq_item.bypass_B)
	{
		ignore_bins ignore_op=binsof(ALU_cp.Bins_bitwise);
		ignore_bins ignore_red=binsof(red_op_A.red_op_A_0)&& binsof(red_op_B.red_op_B_0);
	}
	
	endgroup 
		
	function new (string name="coverage",uvm_component parent=null );
		super.new(name,parent);
		cov_group=new();
	endfunction 
		
	function void build_phase(uvm_phase phase );
		super.build_phase(phase);
		coverage_export=new("coverage_export",this);
		coverage_fifo=new("coverage_fifo",this);
	endfunction 


	function void connect_phase(uvm_phase phase);
			super.connect_phase(phase);
			coverage_export.connect(coverage_fifo.analysis_export);
		endfunction 

	task run_phase(uvm_phase phase );
			super.run_phase(phase);
			cov_seq_item=seq_item::type_id::create("cov_seq_item");
			forever begin
			coverage_fifo.get(cov_seq_item);
			cov_group.sample();
			end
		endtask

	endclass 
endpackage 