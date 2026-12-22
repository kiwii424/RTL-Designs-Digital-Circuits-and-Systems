
`include "Handshake_syn.v"

module CDC(
	// Input signals
	clk_1,
	clk_2,
	rst_n,
	in_valid,
	in_data,
	// Output signals
	out_valid,
	out_data
);

input clk_1; 
input clk_2;			
input rst_n;
input in_valid;
input[7:0]in_data;

output logic out_valid;
output logic [4:0]out_data; 			

// ---------------------------------------------------------------------
// logic declaration                 
// ---------------------------------------------------------------------	



typedef enum logic[1:0] {S_wait_input, S_wait_sync_idle, S_send_data} state_1;
state_1 curr_1 ,next_1;

typedef enum logic[1:0] {S_wait_sync_high, S_out, S_wait_sync_low} state_2;
state_2 curr_2 ,next_2;

logic [7:0] in, d_out;
logic handshake, d_valid, sready;

logic [4:0] out;

// ---------------------------------------------------------------------
// design              
// ---------------------------------------------------------------------



// ---------------------------------------------------------------------
// FSM clk1            
// ---------------------------------------------------------------------
always_ff @(posedge clk_1 or negedge rst_n) begin
	if (!rst_n) curr_1 <= S_wait_input;
	else curr_1 <= next_1;
end

always_comb begin
	case(curr_1) 
		S_wait_input: 
			if(in_valid) next_1 = S_wait_sync_idle;
			else next_1 = S_wait_input;

		S_wait_sync_idle: 
			if(handshake) next_1 = S_send_data;
			else next_1 = S_wait_sync_idle;

		S_send_data: 
			next_1 = S_wait_input;

		default:
			next_1 = S_wait_input;

	endcase
end

// ---------------------------------------------------------------------
// FSM clk2            
// ---------------------------------------------------------------------

always_ff @(posedge clk_2 or negedge rst_n) begin
	if (!rst_n) curr_2 <= S_wait_sync_high;
	else curr_2 <= next_2;
end

always_comb begin
	case(curr_2) 
		S_wait_sync_high: 
			if(d_valid) next_2 = S_out;
			else next_2 = S_wait_sync_high;

		S_out: 
			next_2 = S_wait_sync_low;

		S_wait_sync_low: 
			if(d_valid) next_2 = S_wait_sync_low;
			else next_2 = S_wait_sync_high;

		default:
			next_2 = S_wait_sync_high;

	endcase
end

// ---------------------------------------------------------------------
// input           
// ---------------------------------------------------------------------

always_ff @(posedge clk_1 or negedge rst_n) begin
	if (!rst_n) begin
		in <= 0;
	end
	else if(in_valid) begin
		in <= in_data;
	end
	else begin
		in <= in;
	end
end

assign sready = (curr_1 == S_send_data)? 1 : 0;


// ---------------------------------------------------------------------
// output           
// ---------------------------------------------------------------------
assign out = d_out[7:4] + d_out[3:0];

always_ff @(posedge clk_2 or negedge rst_n) begin
	if (!rst_n) begin
		out_valid <= 0;
		out_data <= 0;
	end
	else if(curr_2 == S_out) begin
		out_valid <= 1;
		out_data <= out;
	end
	else begin
		out_valid <= 0;
		out_data <= 0;
	end
end


Handshake_syn sync(
					.sclk(clk_1), 
					.dclk(clk_2), 
					.rst_n(rst_n),
					.sready(sready), 
					.din(in), 
					.sidle(handshake),
					.dbusy(0),
					.dvalid(d_valid),
					.dout(d_out)
);


		
endmodule