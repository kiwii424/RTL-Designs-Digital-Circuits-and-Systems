module SIPO(
	// input signals
	clk,
	rst_n,
	in_valid,
	s_in,
	
	// output signals
	out_valid,
	p_out
);

//---------------------------------------------------------------------
//   INPUT AND OUTPUT DECLARATION                         
//---------------------------------------------------------------------
input clk, rst_n;
input in_valid;
input s_in;
output logic out_valid;
output logic [3:0] p_out;
//---------------------------------------------------------------------
//   LOGIC DECLARATION
//---------------------------------------------------------------------


logic [3:0] shift_reg;
//---------------------------------------------------------------------
//   Your design                        
//---------------------------------------------------------------------
always_ff@(posedge clk, negedge rst_n)begin
		if(!rst_n) begin 
			shift_reg <= 4'b0;
        	out_valid <= 1'b0;
		end
		else if(in_valid) begin
			shift_reg <= {shift_reg[2:0], s_in};
			out_valid <= 1'b1;  
		end
		else 
			out_valid <= 1'b0;
	end

	assign p_out = shift_reg;

endmodule