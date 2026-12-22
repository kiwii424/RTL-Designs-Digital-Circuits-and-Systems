module DCSTCO(
    // Input signals
	clk,
	rst_n,
    in_valid,
	target_product,
    // Output signals
    out_valid,
	ten,
	five,
	one,
	run_out_ing,
	// AHB-interconnect input signals
	ready_refri,
	ready_kitch,
	// AHB-interconnect output signals
	valid_refri,
	valid_kitch,
	product_out,
	number_out
);

//---------------------------------------------------------------------
//   INPUT AND OUTPUT DECLARATION                         
//---------------------------------------------------------------------
input        clk, rst_n ;
input        in_valid ;
input        [11:0] target_product ;
input        ready_refri ;
input        ready_kitch ;
output logic out_valid ;
output logic [3:0] ten ;
output logic five ;
output logic [2:0] one ;
output logic run_out_ing ;
output logic valid_refri ;
output logic valid_kitch ;
output logic product_out ;
output logic [5:0] number_out ; 

//---------------------------------------------------------------------
//   PARAMETER
//---------------------------------------------------------------------

parameter S_idle = 2'b00;
parameter S_sell = 2'b01;
parameter S_lack = 2'b10;
parameter S_cal = 2'b11;

//---------------------------------------------------------------------
//   LOGIC DECLARATION
//---------------------------------------------------------------------

logic [1:0] cur_state, next_state;
logic [2:0] nugget, fried_rice, apple, peach;
logic 		nugget_lack, fried_rice_lack, apple_lack, peach_lack;
logic [9:0] total, total_next;
logic [3:0] ten_tmp;
logic 		five_tmp;
logic [2:0] one_tmp;
logic 		handshack;
logic 		lack;

//---------------------------------------------------------------------
//   DON'T MODIFIED THE REGISTER'S NAME (PRODUCT REGISTER)
//---------------------------------------------------------------------
logic [6:0] nugget_in_shop, fried_rice_in_shop ;
logic [6:0] apple_in_shop , peach_in_shop ;
//---------------------------------------------------------------------

//---------------------------------------------------------------------
//   FSM
//---------------------------------------------------------------------


always_ff @(posedge clk, negedge rst_n ) begin : state_change
	if(!rst_n) cur_state <= 0;
	else cur_state <= next_state;
end


assign lack = ((nugget_in_shop < target_product[11:9]) || (fried_rice_in_shop < target_product[8:6]) 
					|| (apple_in_shop < target_product[5:3]) || (peach_in_shop < target_product[2:0]));
always_comb begin
	case(cur_state)
		S_idle : begin
			if(in_valid) begin
				if(!lack) next_state <= S_cal;
				else next_state <= S_lack;
			end
			else next_state <= S_idle;
		end

		S_cal : begin
			next_state <= S_sell; 
		end

		S_sell : begin
			next_state <= S_idle;
		end

		S_lack : begin
			next_state <= S_lack;
			if((!nugget_lack) && (!fried_rice_lack) && (!apple_lack) && (!peach_lack))
				next_state <= S_idle;
		end

		default : next_state <= S_idle;

	endcase
end

always_ff @(negedge rst_n, posedge clk) begin
	if(!rst_n) begin
		nugget <= 0;
		fried_rice <= 0;
		apple <= 0;
		peach <= 0;
	end
	else begin
		if(in_valid) begin
			nugget <= target_product[11:9];
			fried_rice <= target_product[8:6];
			apple <= target_product[5:3];
			peach <= target_product[2:0];
		end
		else begin
			nugget <= nugget;
			fried_rice <= fried_rice;
			apple <= apple;
			peach <= peach;
		end
	end
end


assign nugget_lack = (nugget_in_shop < nugget) ? 1 : 0;
assign fried_rice_lack = (fried_rice_in_shop < fried_rice) ? 1 : 0;
assign apple_lack = (apple_in_shop < apple) ? 1 : 0;
assign peach_lack = (peach_in_shop < peach) ? 1 : 0;

//---------------------------------------------------------------------
//   sell
//---------------------------------------------------------------------

always_ff@(negedge rst_n , posedge clk) begin
	if(!rst_n) begin
		nugget_in_shop <= 0;
		fried_rice_in_shop <= 0;
		apple_in_shop <= 0;
		peach_in_shop <= 0;
	end
	else begin
		if(cur_state == S_sell) begin
			nugget_in_shop  <= nugget_in_shop - nugget;
			fried_rice_in_shop <= fried_rice_in_shop - fried_rice;
			apple_in_shop <= apple_in_shop - apple;
			peach_in_shop <= peach_in_shop - peach;
		end
		else if(handshack) begin
			if(valid_kitch) begin
				if(product_out) begin
					nugget_in_shop <= 50;
					fried_rice_in_shop <= fried_rice_in_shop;
					apple_in_shop <= apple_in_shop;
					peach_in_shop <= peach_in_shop;
				end
				else begin
					nugget_in_shop <= nugget_in_shop;
					fried_rice_in_shop <= 50;
					apple_in_shop <= apple_in_shop;
					peach_in_shop <= peach_in_shop;
				end
			end
			else if(valid_refri) begin
				if(product_out) begin
					nugget_in_shop <= nugget_in_shop;
					fried_rice_in_shop <= fried_rice_in_shop;
					apple_in_shop <= 50;
					peach_in_shop <= peach_in_shop;
				end
				else begin
					nugget_in_shop <= nugget_in_shop;
					fried_rice_in_shop <= fried_rice_in_shop;
					apple_in_shop <= apple_in_shop;
					peach_in_shop <= 50;
				end
			end

		end

	end

end

logic [5:0] nugget_price;
assign nugget_price = { (nugget[2] & nugget[1]),
						(~nugget[2] & nugget[1] & nugget[0]) | (nugget[2] & ~nugget[1]),
						(~nugget[2] & nugget[1] & ~nugget[0]) | (nugget[2] & ~nugget[1]) | (nugget[2] & nugget[0]),
						(~nugget[1] & nugget[0]) | (nugget[1] & ~nugget[0]),
						(nugget[0])};
// assign fried_rice_price = {(fried_rice[2] & fried_rice[1] & fried_rice[0]), 
// 							(fried_rice[2] & ~fried_rice[1]) | (fried_rice[2] & ~fried_rice[0]), 
// 							(~fried_rice[2] & fried_rice[1]) | (fried_rice[2] & ~fried_rice[1] & fried_rice[0]) | (fried_rice[1] & ~fried_rice[0]),
// 							(~fried_rice[2] & fried_rice[0]) | (fried_rice[2] & ~fried_rice[0]),
// 							(fried_rice[1]), (fried_rice[0])};

always_comb begin
	if(cur_state == S_cal) begin
		total_next = (nugget_price + fried_rice) + (fried_rice + fried_rice)  + (fried_rice + fried_rice) + (apple + apple) + (peach + peach) + (peach + peach);
	end
	else total_next = total;
end

always_ff @(negedge rst_n, posedge clk) begin 
	if(!rst_n) total <= 0;
	else total <= total_next;
end

always_comb begin
	ten_tmp = total / 10;
	five_tmp = (total % 10 >= 5) ? 1 : 0;
	one_tmp = (total % 10 ) - (five_tmp ? 5 : 0);
end

assign out_valid = (next_state == S_idle && cur_state == S_lack) || (cur_state == S_sell) ? 1 : 0;
assign run_out_ing = (next_state == S_idle && cur_state == S_lack) ? 1 : 0;

always_comb begin
	ten = 0;
	five = 0;
	one = 0;
	if(cur_state == S_sell && out_valid) begin
		ten = ten_tmp;
		five = five_tmp;
		one = one_tmp;
	end 
end

//---------------------------------------------------------------------
//   lack
//---------------------------------------------------------------------

assign handshack = (valid_kitch && ready_kitch || valid_refri && ready_refri);

always_comb begin
	if(cur_state == S_lack) begin
		if(nugget_lack || fried_rice_lack) begin
			valid_kitch = 1;
			valid_refri = 0;
			product_out = (nugget_lack) ? 1 : 0;
			number_out = (nugget_lack) ? (50 - nugget_in_shop) : (50 - fried_rice_in_shop);
		end
		else if(apple_lack || peach_lack) begin
			valid_kitch = 0;
			valid_refri = 1;
			product_out = (apple_lack) ? 1 : 0;
			number_out = (apple_lack) ? (50 - apple_in_shop) : (50 - peach_in_shop);
		end
		else begin
			valid_kitch = 0;
			valid_refri = 0;
			product_out = 0;
			number_out = 0;
		end
	end
	else begin
		valid_kitch = 0;
		valid_refri = 0;
		product_out = 0;
		number_out = 0;
	end
end


endmodule