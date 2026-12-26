module ALSU (the_interface.DUT inter);
  parameter INPUT_PRIORITY = "A";
  parameter FULL_ADDER     = "ON";

  reg red_op_A_reg, red_op_B_reg, bypass_A_reg, bypass_B_reg, direction_reg, serial_in_reg;
  reg signed [1:0] cin_reg;
  reg [2:0] opcode_reg;
  reg signed [2:0] A_reg, B_reg;

  wire invalid_red_op, invalid_opcode, invalid;

  // Invalid handling
  assign invalid_red_op = (red_op_A_reg | red_op_B_reg) & (opcode_reg[1] | opcode_reg[2]);
  assign invalid_opcode = opcode_reg[1] & opcode_reg[2];
  assign invalid        = invalid_red_op | invalid_opcode;

  // Registering input signals
  always @(posedge inter.clk or posedge inter.rst) begin
    if (inter.rst) begin
      cin_reg       <= 0;
      red_op_B_reg  <= 0;
      red_op_A_reg  <= 0;
      bypass_B_reg  <= 0;
      bypass_A_reg  <= 0;
      direction_reg <= 0;
      serial_in_reg <= 0;
      opcode_reg    <= 0;
      A_reg         <= 0;
      B_reg         <= 0;
    end else begin
      cin_reg       <= inter.cin;
      red_op_B_reg  <= inter.red_op_B;
      red_op_A_reg  <= inter.red_op_A;
      bypass_B_reg  <= inter.bypass_B;
      bypass_A_reg  <= inter.bypass_A;
      direction_reg <= inter.direction;
      serial_in_reg <= inter.serial_in;
      opcode_reg    <= inter.opcode;
      A_reg         <= inter.A;
      B_reg         <= inter.B;
    end
  end

  // LEDs output blinking
  always @(posedge inter.clk or posedge inter.rst) begin
    if (inter.rst) begin
      inter.leds <= 0;
    end else begin
      if (invalid)
        inter.leds <= ~inter.leds;
      else
        inter.leds <= 0;
    end
  end

  // ALSU output processing
  always @(posedge inter.clk or posedge inter.rst) begin
    if (inter.rst) begin
      inter.out <= 0;
    end else begin
      if (bypass_A_reg && bypass_B_reg)
        inter.out <= (INPUT_PRIORITY == "A") ? A_reg : B_reg;
      else if (bypass_A_reg)
        inter.out <= A_reg;
      else if (bypass_B_reg)
        inter.out <= B_reg;
      else if (invalid)
        inter.out <= 0;
      else begin
        case (opcode_reg)
          3'h0: begin
            if (red_op_A_reg && red_op_B_reg)
              inter.out <= (INPUT_PRIORITY == "A") ? |A_reg : |B_reg;
            else if (red_op_A_reg)
              inter.out <= |A_reg;
            else if (red_op_B_reg)
              inter.out <= |B_reg;
            else
              inter.out <= A_reg | B_reg;
          end

          3'h1: begin
            if (red_op_A_reg && red_op_B_reg)
              inter.out <= (INPUT_PRIORITY == "A") ? ^A_reg : ^B_reg;
            else if (red_op_A_reg)
              inter.out <= ^A_reg;
            else if (red_op_B_reg)
              inter.out <= ^B_reg;
            else
              inter.out <= A_reg ^ B_reg;
          end

          3'h2: begin
            if (FULL_ADDER == "ON")
              inter.out <= A_reg + B_reg + cin_reg;
            else
              inter.out <= A_reg + B_reg;
          end

          3'h3: inter.out <= A_reg * B_reg;

          3'h4: begin
            if (direction_reg)
              inter.out <= {inter.out[4:0], serial_in_reg};
            else
              inter.out <= {serial_in_reg, inter.out[5:1]};
          end

          3'h5: begin
            if (direction_reg)
              inter.out <= {inter.out[4:0], inter.out[5]};
            else
              inter.out <= {inter.out[0], inter.out[5:1]};
          end
        endcase
      end
    end
  end

endmodule