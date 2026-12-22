module DCSformer(
	// Input signals
	clk,
	rst_n,
	i_valid,
	w_valid,
	i_data,
	w_data,
	// Output signals
	w_ready,
	o_valid,
	o_data
);

//---------------------------------------------------------------------
//   INPUT AND OUTPUT DECLARATION                         
//---------------------------------------------------------------------
input               clk, rst_n, i_valid, w_valid;
input         [7:0] i_data, w_data;
output logic        w_ready, o_valid;
output logic [31:0] o_data;


logic [7:0] pre_data;


logic [3:0] matrix_y_count, y, matrix_x_count, w_count; 
logic [2:0] i, i_temp, j, out_count, w_data_count, x;
logic [7:0] matrix[8][16], w[8];
logic [31:0] out[8], mm[8][8], avg, mul0[8], mul1[8];
logic [31:0] temp1, temp2, temp3, temp4, temp5, temp6, temp7, temp8;

typedef enum logic[2:0] {S_idle, S_in, S_avg, S_w, S_sum, S_wait} state;
state curr, next; 
//---------------------------------------------------------------------
//   Your design                       
//---------------------------------------------------------------------

always_ff @(posedge clk, negedge rst_n) begin
	if(!rst_n) curr <= S_idle;
	else if(i_valid) curr <= S_in;
	else curr <= next;
end

always_comb begin 
	case(curr) 
		S_idle: next = (i_valid) ? S_in : S_idle;
		S_in: 	next = (matrix_x_count == 8 && matrix_y_count == 1) ? S_sum : S_in;
		S_sum: 	next = (j == 7) ? S_avg : S_sum;
		S_avg:  next = S_w;
		S_w: 	next = (w_count == 8) ? (i == 0) ? S_wait : S_sum : S_w; 
		S_wait: next = (out_count == 7) ? S_idle : S_wait;
		default: next = S_idle;
	endcase
end

always_ff @(posedge clk) begin
	if(i_valid) pre_data <= i_data;
	else pre_data <= 0;
end

always_ff @(posedge clk) begin
	if(curr == S_in || i_valid)begin
		matrix_x_count <= (matrix_y_count == 15) ? matrix_x_count + 1 : matrix_x_count;
		matrix_y_count <= matrix_y_count + 1;
	end
	else begin
		matrix_x_count <= 0;
		matrix_y_count <= 0;
	end
end

always_ff @(posedge clk) begin
	if(i_valid) begin
		matrix[matrix_x_count][matrix_y_count] <= i_data;
	end
	else begin
		for (int index = 0; index <= 7; index ++) begin
			for (int indey = 0; indey <= 15; indey ++) begin
				matrix[index][indey] <= 0;
			end
		end
	end
end

assign y = (matrix_y_count == 0) ? 15 : matrix_y_count - 1;
always_ff @(posedge clk) begin
	mul0[0] <= pre_data[7:4] * matrix[0][y];  //00 ~ 07
	mul1[0] <= pre_data[3:0] * matrix[0][y];
	
	mul0[1] <= pre_data[7:4] * matrix[1][y];  //11 ~ 17
	mul1[1] <= pre_data[3:0] * matrix[1][y];

	mul0[2] <= pre_data[7:4] * matrix[2][y];  //22 ~ 27
	mul1[2] <= pre_data[3:0] * matrix[2][y];

	mul0[3] <= pre_data[7:4] * matrix[3][y];  //33 ~ 37
	mul1[3] <= pre_data[3:0] * matrix[3][y];

	mul0[4] <= pre_data[7:4] * matrix[4][y];  //44 ~ 47
	mul1[4] <= pre_data[3:0] * matrix[4][y];

	mul0[5] <= pre_data[7:4] * matrix[5][y];  //55 ~ 57
	mul1[5] <= pre_data[3:0] * matrix[5][y];

	mul0[6] <= pre_data[7:4] * matrix[6][y];  //66 ~ 67
	mul1[6] <= pre_data[3:0] * matrix[6][y];

	mul0[7] <= pre_data[7:4] * matrix[7][y];  //77 
	mul1[7] <= pre_data[3:0] * matrix[7][y];
end

assign x = ((matrix_y_count == 0 || matrix_y_count == 1 ) && matrix_x_count != 0) ? matrix_x_count - 1 : matrix_x_count;
always_ff @(posedge clk) begin
	if(curr == S_idle) begin
		for (int index = 0; index <= 7; index ++) begin
			for (int indey = 0; indey <= 7; indey ++) begin
				mm[index][indey] <= 0;
			end
		end
	end
	else if(curr == S_in) begin
		for (int index = 0; index <= x; index ++) begin
			mm[index][x] <= mm[index][x] + (mul0[index] << 4) + mul1[index];	
		end
	end
	else begin
		for (int index = 0; index <= 7; index ++) begin
			for (int indey = 0; indey <= 7; indey ++) begin
				mm[index][indey] <= mm[index][indey];
			end
		end
	end
end

always_ff @(posedge clk) begin
	if(curr == S_sum) begin
		if(i <= j) avg <= avg + mm[i][j];
		else avg <= avg + mm[j][i];
	end
	else if(curr == S_avg) begin
		avg <= avg >> 3;
	end
	else if(curr == S_idle || (curr == S_w && w_count == 7)) begin
		avg <= 0;
	end
	else begin
		avg <= avg;
	end
end

always_ff @(posedge clk) begin
	if(curr == S_sum) begin
		i <= (j == 7) ? i + 1 : i;
		j <= j + 1;
	end
	else if(curr == S_idle) begin
		i <= 0;
		j <= 0;
	end
	else begin
		i <= i;
		j <= j;
	end
end

assign w_ready = (curr == S_sum && i == 0 && j == 0) ? 1 : 0;
always_ff @(posedge clk) begin
	w_data_count <= (w_valid) ? w_data_count + 1 : 0;
end
always_ff @(posedge clk) begin
	if(w_valid) begin
		w[w_data_count] <= w_data;
	end else begin
		w[0] <= w[0];
		w[1] <= w[1];
		w[2] <= w[2];
		w[3] <= w[3];
		w[4] <= w[4];
		w[5] <= w[5];
		w[6] <= w[6];
		w[7] <= w[7];
	end
end

always_ff @(posedge clk) begin
	w_count <= (curr == S_w) ? w_count + 1 : 0;
end

assign i_temp = (i == 0) ? 7 : i - 1;
always_ff @(posedge clk) begin
	if(curr == S_w) begin
		if(i_temp <= w_count) begin
			if(mm[i_temp][w_count] >= avg) begin
				temp1 <= w[w_count] * mm[i_temp][w_count][31:28];
				temp2 <= w[w_count] * mm[i_temp][w_count][27:24];
				temp3 <= w[w_count] * mm[i_temp][w_count][23:20];
				temp4 <= w[w_count] * mm[i_temp][w_count][19:16];
				temp5 <= w[w_count] * mm[i_temp][w_count][15:12];
				temp6 <= w[w_count] * mm[i_temp][w_count][11:8];
				temp7 <= w[w_count] * mm[i_temp][w_count][7:4];
				temp8 <= w[w_count] * mm[i_temp][w_count][3:0];
			end
			else begin
				temp1 <= 0;
				temp2 <= 0;
				temp3 <= 0;
				temp4 <= 0;
				temp5 <= 0;
				temp6 <= 0;
				temp7 <= 0;
				temp8 <= 0;
			end
		end
		else begin
			if(mm[w_count][i_temp] >= avg) begin
				temp1 <= w[w_count] * mm[w_count][i_temp][31:28];
				temp2 <= w[w_count] * mm[w_count][i_temp][27:24];
				temp3 <= w[w_count] * mm[w_count][i_temp][23:20];
				temp4 <= w[w_count] * mm[w_count][i_temp][19:16];
				temp5 <= w[w_count] * mm[w_count][i_temp][15:12];
				temp6 <= w[w_count] * mm[w_count][i_temp][11:8];
				temp7 <= w[w_count] * mm[w_count][i_temp][7:4];
				temp8 <= w[w_count] * mm[w_count][i_temp][3:0];

				// temp1 <= w[w_count] * mm[w_count][i_temp][31:23];
				// temp2 <= w[w_count] * mm[w_count][i_temp][22:16];
				// temp3 <= w[w_count] * mm[w_count][i_temp][15:8];
				// temp4 <= w[w_count] * mm[w_count][i_temp][7:0];
			end
			else begin
				temp1 <= 0;
				temp2 <= 0;
				temp3 <= 0;
				temp4 <= 0;
				temp5 <= 0;
				temp6 <= 0;
				temp7 <= 0;
				temp8 <= 0;
			end
		end
	end
	else begin
		temp1 <= 0;
		temp2 <= 0;
		temp3 <= 0;
		temp4 <= 0;
		temp5 <= 0;
		temp6 <= 0;
		temp7 <= 0;
		temp8 <= 0;
	end
end
always_ff @(posedge clk) begin
	if(curr == S_w || curr == S_wait) begin
		out[i_temp] <= out[i_temp] + (temp1 << 28) + (temp2 << 24) + (temp3 << 20) + (temp4 << 16) + (temp5 << 12) + (temp6 << 8) + (temp7 << 4) + temp8;
	end 
	else if(curr == S_idle)begin
		out[0] <= 0;
		out[1] <= 0;
		out[2] <= 0;
		out[3] <= 0;
		out[4] <= 0;
		out[5] <= 0;
		out[6] <= 0;
		out[7] <= 0;
	end 
	else begin
		out[0] <= out[0];
		out[1] <= out[1];
		out[2] <= out[2];
		out[3] <= out[3];
		out[4] <= out[4];
		out[5] <= out[5];
		out[6] <= out[6];
		out[7] <= out[7];
	end
end

always_ff @(posedge clk) begin
	out_count <= (i == 0 && (w_count > 1 || curr == S_wait)) ? out_count + 1 : 0;
end

always_ff @(posedge clk, negedge rst_n) begin
	if(!rst_n) begin
		o_valid <= 0;
		o_data <= 0;
	end
	else if(i == 0 && (w_count > 1 || curr == S_wait)) begin
		o_valid <= 1;
		o_data <= out[out_count];
	end 
	else begin
		o_valid <= 0;
		o_data <= 0;
	end
end


endmodule
