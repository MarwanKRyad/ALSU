module ALSU_assertion #
(parameter INPUT_PRIORITY = "A",
parameter FULL_ADDER = "ON")
(the_interface.DUT inter);
import shared_pkg::*;
logic invalid_red_op, invalid_opcode, invalid;
reg signed [1:0] cin_reg;
always @(posedge inter.clk or posedge inter.rst) begin
  if (inter.rst) 
    cin_reg <= 0;
  else           
    cin_reg <= inter.cin;
end

assign invalid_red_op = (inter.red_op_A | inter.red_op_B ) & (inter.opcode[1] | inter.opcode[2]);
assign invalid_opcode = inter.opcode[1] & inter.opcode[2];
assign invalid = invalid_red_op | invalid_opcode;

always_comb begin
	if(inter.rst==1) 
 assert final(inter.out==0 && inter.leds==0);
end


/*..................................................... and..............................................*/
property p_or_ab;
@(posedge(inter.clk)) disable iff(inter.rst)
(inter.opcode==OR) && (inter.bypass_A==0) && (inter.bypass_B==0) && (inter.red_op_A==0) && (inter.red_op_B==0) |=> ##1 inter.out== ( $past(inter.A,2) | $past(inter.B,2) ); 
endproperty

property p_or_a;
@(posedge(inter.clk)) disable iff(inter.rst)
(inter.opcode==OR) && (inter.bypass_A==0) && (inter.bypass_B==0) && (inter.red_op_A==1) && (inter.red_op_B==0) |=> ##1 inter.out== | ($past(inter.A,2)); 
endproperty


property p_or_b;
@(posedge(inter.clk)) disable iff(inter.rst)
(inter.opcode==OR) && (inter.bypass_A==0) && (inter.bypass_B==0) && (inter.red_op_A==0) && (inter.red_op_B==1) |=> ##1 inter.out== | ($past(inter.B,2)); 
endproperty

property p_or_a_b;
@(posedge(inter.clk)) disable iff(inter.rst)
(inter.opcode==OR) && (inter.bypass_A==0) && (inter.bypass_B==0) && (inter.red_op_A==1) && (inter.red_op_B==1) |=> ##1 inter.out== ( (INPUT_PRIORITY == "A")? |($past(inter.A,2)):|($past(inter.B,2))); 
endproperty

/*..................................................... xor..............................................*/
property p_xor_ab;
@(posedge(inter.clk)) disable iff(inter.rst)
(inter.opcode==XOR) && (inter.bypass_A==0) && (inter.bypass_B==0) && (inter.red_op_A==0) && (inter.red_op_B==0) |=> ##1 inter.out== ( $past(inter.A,2) ^ $past(inter.B,2) ); 
endproperty

property p_xor_a;
@(posedge(inter.clk)) disable iff(inter.rst)
(inter.opcode==XOR) && (inter.bypass_A==0) && (inter.bypass_B==0) && (inter.red_op_A==1) && (inter.red_op_B==0) |=> ##1 inter.out== ^ ($past(inter.A,2)); 
endproperty

property p_xor_b;
@(posedge(inter.clk)) disable iff(inter.rst)
(inter.opcode==XOR) && (inter.bypass_A==0) && (inter.bypass_B==0) && (inter.red_op_A==0) && (inter.red_op_B==1) |=> ##1 inter.out== ^ ($past(inter.B,2)); 
endproperty

property p_xor_a_b;
@(posedge(inter.clk)) disable iff(inter.rst)
(inter.opcode==XOR) && (inter.bypass_A==0) && (inter.bypass_B==0) && (inter.red_op_A==1) && (inter.red_op_B==1) |=> ##1 inter.out== ( (INPUT_PRIORITY == "A")? ^($past(inter.A,2)):^($past(inter.B,2))); 
endproperty

/*..................................................... Addition..............................................*/
property p_add;
@(posedge(inter.clk)) disable iff(inter.rst)
(inter.opcode==ADD) && (inter.bypass_A==0) && (inter.bypass_B==0) && (!invalid)  |=> ##1 inter.out== ( (FULL_ADDER == "ON")? ($past(inter.A,2) + $past(inter.B,2) + signed'({1'b0,$past(inter.cin,2)}) ):($past(inter.A,2) + $past(inter.B,2) ) ); 
endproperty

/*..................................................... MULT..............................................*/
property p_mult;
@(posedge(inter.clk)) disable iff(inter.rst)
(inter.opcode==MULT) && (inter.bypass_A==0) && (inter.bypass_B==0) && (!invalid)  |=> ##1 inter.out== $past(inter.A,2) * $past(inter.B,2); 
endproperty

/*..................................................... SHIFT..............................................*/
property p_shift;
@(posedge(inter.clk)) disable iff(inter.rst)
(inter.opcode==SHIFT) && (inter.bypass_A==0) && (inter.bypass_B==0) && (!invalid) |=> ##1 inter.out==(($past(inter.direction,2)==1)? ({$past(inter.out[4:0]),$past(inter.serial_in,2)}):({$past(inter.serial_in,2),$past(inter.out[5:1])})) ; 
endproperty

/*..................................................... ROTATE..............................................*/
property p_rotate;
@(posedge(inter.clk)) disable iff(inter.rst)
(inter.opcode==ROTATE) && (inter.bypass_A==0) && (inter.bypass_B==0) && (!invalid) |=> ##1 inter.out==(($past(inter.direction,2)==1)? ({($past(inter.out[4:0])),($past(inter.out[5]))}):({($past(inter.out[0])),($past(inter.out[5:1]))})) ; 
endproperty

/*..................................................... INVALID && VALID..............................................*/
property p_invalid_out;
@(posedge(inter.clk)) disable iff(inter.rst)
invalid && (inter.bypass_A==0) && (inter.bypass_B==0) |=> ##1 inter.out== 0  ; 
endproperty

property p_invalid_led;
@(posedge(inter.clk)) disable iff(inter.rst)
invalid  |=> ##1 inter.leds == ~($past(inter.leds));
endproperty

property p_valid_led;
@(posedge(inter.clk)) disable iff(inter.rst)
!invalid |=> ##1 inter.leds == 16'd0;
endproperty

/*..................................................... bypass..............................................*/
property p_bypass_a_out;
@(posedge(inter.clk)) disable iff(inter.rst)
(inter.bypass_A==1) && (inter.bypass_B==0) |=> ##1 inter.out==$past(inter.A,2); 
endproperty

property p_bypass_b_out;
@(posedge(inter.clk)) disable iff(inter.rst)
(inter.bypass_A==0) && (inter.bypass_B==1) |=> ##1 inter.out==$past(inter.B,2); 
endproperty


property p_bypass_ab_a;
@(posedge(inter.clk)) disable iff(inter.rst)
(inter.bypass_A==1) && (inter.bypass_B==1) |=> ##1 inter.out== ( (INPUT_PRIORITY == "A")? $past(inter.A,2):$past(inter.B,2)); 
endproperty

// ==================== Assert Properties ====================
// Bypass
assert_bypass_a_out: assert property (p_bypass_a_out);
assert_bypass_b_out: assert property (p_bypass_b_out);
assert_bypass_ab_a:  assert property (p_bypass_ab_a);

// OR
assert_or_ab:        assert property (p_or_ab);
assert_or_a:         assert property (p_or_a);
assert_or_b:         assert property (p_or_b);
assert_or_a_b:       assert property (p_or_a_b);

// XOR
assert_xor_ab:       assert property (p_xor_ab);
assert_xor_a:        assert property (p_xor_a);
assert_xor_b:        assert property (p_xor_b);
assert_xor_a_b:      assert property (p_xor_a_b);

// ADD
assert_add:          assert property (p_add);

// MULT
assert_mult:         assert property (p_mult);

// SHIFT
assert_shift:        assert property (p_shift);

// ROTATE
assert_rotate:       assert property (p_rotate);

//INVALID && VALID
assert_invalid_out:  assert property (p_invalid_out);
assert_invalid_led:  assert property (p_invalid_led);
assert_valid_led:    assert property (p_valid_led);

// ==================== Cover Properties ====================
// Bypass
cover_bypass_a_out:  cover property (p_bypass_a_out);
cover_bypass_b_out:  cover property (p_bypass_b_out);
cover_bypass_ab_a:   cover property (p_bypass_ab_a);

// OR
cover_or_ab:         cover property (p_or_ab);
cover_or_a:          cover property (p_or_a);
cover_or_b:          cover property (p_or_b);
cover_or_a_b:        cover property (p_or_a_b);

// XOR
cover_xor_ab:        cover property (p_xor_ab);
cover_xor_a:         cover property (p_xor_a);
cover_xor_b:         cover property (p_xor_b);
cover_xor_a_b:       cover property (p_xor_a_b);

// ADD
cover_add:           cover property (p_add);

// MULT
cover_mult:          cover property (p_mult);

// SHIFT 
cover_shift:         cover property (p_shift);

// ROTATE
cover_rotate:        cover property (p_rotate);

//INVALID && VALID
cover_invalid_out:   cover property (p_invalid_out);
cover_invalid_led:   cover property (p_invalid_led);
cover_valid_led:     cover property (p_valid_led);
endmodule 