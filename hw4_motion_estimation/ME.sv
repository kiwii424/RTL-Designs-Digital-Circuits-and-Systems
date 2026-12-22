module ME(
    // Input signals
	clk,
	rst_n,
    block_valid,
	area_valid,
    in_data,
    // Output signals
    out_valid,
    out_vector
);

//---------------------------------------------------------------------
//   INPUT AND OUTPUT DECLARATION                         
//---------------------------------------------------------------------
input clk, rst_n, block_valid, area_valid;
input [7:0] in_data;

output logic out_valid;
output logic signed [2:0] out_vector;

//---------------------------------------------------------------------
//   LOGIC DECLARATION
//---------------------------------------------------------------------

logic [7:0] block[4][4], area[8][4];
logic [1:0] i_tmp, j_tmp, i, j; //in_data to block
logic [7:0] c, c_tmp; //area_count
logic [2:0] x_change, y_change; 
logic [8:0] diff, diff_tmp[16], comple[16];
logic [15:0] diff_sum[4], temp[4];
logic [15:0] sum, min_val;
logic signed [2:0] min_x, min_y, x, y;

//---------------------------------------------------------------------
//   input                       
//---------------------------------------------------------------------

always_ff @(posedge clk) begin
    if(block_valid) begin
        block[i_tmp][j_tmp] <= in_data;
    end
    else begin
        block[0][0] <= block[0][0];     block[0][2] <= block[0][2]; 
        block[1][0] <= block[1][0];     block[1][2] <= block[1][2]; 
        block[2][0] <= block[2][0];     block[2][2] <= block[2][2]; 
        block[3][0] <= block[3][0];     block[3][2] <= block[3][2]; 
        block[0][1] <= block[0][1];     block[0][3] <= block[0][3]; 
        block[1][1] <= block[1][1];     block[1][3] <= block[1][3]; 
        block[2][1] <= block[2][1];     block[2][3] <= block[2][3]; 
        block[3][1] <= block[3][1];     block[3][3] <= block[3][3];   
    end
end

assign i = i_tmp + 1;
assign j = j_tmp + 1;
always_ff @ (posedge clk, negedge rst_n ) begin
    if(!rst_n) begin
        i_tmp <= 0;
        j_tmp <= 0;
    end
    else if(block_valid) begin
        i_tmp <= i;
        if(i_tmp == 3) j_tmp <= j;
    end
    else begin
        i_tmp <= 0;
        j_tmp <= 0;
    end
end

always_ff@(posedge clk) begin 
    if(area_valid) begin
        area[0][0] <= area[1][0];   area[0][1] <= area[1][1];   area[0][2] <= area[1][2];
        area[1][0] <= area[2][0];   area[1][1] <= area[2][1];   area[1][2] <= area[2][2];
        area[2][0] <= area[3][0];   area[2][1] <= area[3][1];   area[2][2] <= area[3][2];
        area[3][0] <= area[4][0];   area[3][1] <= area[4][1];   area[3][2] <= area[4][2];
        area[4][0] <= area[5][0];   area[4][1] <= area[5][1];   area[4][2] <= area[5][2];
        area[5][0] <= area[6][0];   area[5][1] <= area[6][1];   area[5][2] <= area[6][2];
        area[6][0] <= area[7][0];   area[6][1] <= area[7][1];   area[6][2] <= area[7][2];
        area[7][0] <= area[0][1];   area[7][1] <= area[0][2];   area[7][2] <= area[0][3];

        area[0][3] <= area[1][3];
        area[1][3] <= area[2][3];
        area[2][3] <= in_data;
    end
    else begin
        area[0][0] <= 0;   area[0][1] <= 0;   area[0][2] <= 0;   area[0][3] <= 0;
        area[1][0] <= 0;   area[1][1] <= 0;   area[1][2] <= 0;   area[1][3] <= 0;
        area[2][0] <= 0;   area[2][1] <= 0;   area[2][2] <= 0;   area[2][3] <= 0;
        area[3][0] <= 0;   area[3][1] <= 0;   area[3][2] <= 0;   
        area[4][0] <= 0;   area[4][1] <= 0;   area[4][2] <= 0;
        area[5][0] <= 0;   area[5][1] <= 0;   area[5][2] <= 0;
        area[6][0] <= 0;   area[6][1] <= 0;   area[6][2] <= 0;
        area[7][0] <= 0;   area[7][1] <= 0;   area[7][2] <= 0;
    end
end

assign c_tmp = c + 1;
always_ff @(posedge clk, negedge rst_n) begin
    if(!rst_n) c <= 0; 
    else if(block_valid) c <= 0;
    else if(area_valid)  c <= c_tmp;
    else if(c == 64 || c == 65 || c == 66) c <= c_tmp;
    else c <= c;
end

assign diff_tmp[0] = block[0][0] - area[0][0];
assign diff_tmp[1] = block[1][0] - area[1][0];
assign diff_tmp[2] = block[2][0] - area[2][0];
assign diff_tmp[3] = block[3][0] - area[3][0];
assign diff_tmp[4] = block[0][1] - area[0][1];
assign diff_tmp[5] = block[1][1] - area[1][1];
assign diff_tmp[6] = block[2][1] - area[2][1];
assign diff_tmp[7] = block[3][1] - area[3][1];
assign diff_tmp[8] = block[0][2] - area[0][2];
assign diff_tmp[9] = block[1][2] - area[1][2];
assign diff_tmp[10] = block[2][2] - area[2][2];
assign diff_tmp[11] = block[3][2] - area[3][2];
assign diff_tmp[12] = block[0][3] - area[0][3];
assign diff_tmp[13] = block[1][3] - area[1][3];
assign diff_tmp[14] = block[2][3] - area[2][3];
assign diff_tmp[15] = block[3][3] - in_data;

assign comple[0] = (diff_tmp[0][8]) ? (~diff_tmp[0]) + 1 : diff_tmp[0];
assign comple[1] = (diff_tmp[1][8]) ? (~diff_tmp[1]) + 1 : diff_tmp[1];
assign comple[2] = (diff_tmp[2][8]) ? (~diff_tmp[2]) + 1 : diff_tmp[2];
assign comple[3] = (diff_tmp[3][8]) ? (~diff_tmp[3]) + 1 : diff_tmp[3];
assign comple[4] = (diff_tmp[4][8]) ? (~diff_tmp[4]) + 1 : diff_tmp[4];
assign comple[5] = (diff_tmp[5][8]) ? (~diff_tmp[5]) + 1 : diff_tmp[5];
assign comple[6] = (diff_tmp[6][8]) ? (~diff_tmp[6]) + 1 : diff_tmp[6];
assign comple[7] = (diff_tmp[7][8]) ? (~diff_tmp[7]) + 1 : diff_tmp[7];
assign comple[8] = (diff_tmp[8][8]) ? (~diff_tmp[8]) + 1 : diff_tmp[8];
assign comple[9] = (diff_tmp[9][8]) ? (~diff_tmp[9]) + 1 : diff_tmp[9];
assign comple[10] = (diff_tmp[10][8]) ? (~diff_tmp[10]) + 1 : diff_tmp[10];
assign comple[11] = (diff_tmp[11][8]) ? (~diff_tmp[11]) + 1 : diff_tmp[11];
assign comple[12] = (diff_tmp[12][8]) ? (~diff_tmp[12]) + 1 : diff_tmp[12];
assign comple[13] = (diff_tmp[13][8]) ? (~diff_tmp[13]) + 1 : diff_tmp[13];
assign comple[14] = (diff_tmp[14][8]) ? (~diff_tmp[14]) + 1 : diff_tmp[14];
assign comple[15] = (diff_tmp[15][8]) ? (~diff_tmp[15]) + 1 : diff_tmp[15];

assign temp[0] = comple[13] + comple[14] + comple[6];
assign temp[1] = comple[12] + comple[11] + comple[7] + comple[0];
assign temp[2] = comple[9] + comple[10] + comple[8] + comple[1];
assign temp[3] = comple[5] + comple[4] + comple[3] + comple[2];

always_ff@(posedge clk) begin
    if((x_change >= 5 || x_change <= 1) && c > 26) begin
        diff <= comple[15];
        diff_sum[0] <= temp[0];
        diff_sum[1] <= temp[1];
        diff_sum[2] <= temp[2];
        diff_sum[3] <= temp[3];
    end
    else begin
        diff <= 0;
        diff_sum[0] <= 0;
        diff_sum[1] <= 0;
        diff_sum[2] <= 0;
        diff_sum[3] <= 0;
    end
end

assign sum = diff + diff_sum[0] + diff_sum[1] + diff_sum[2] + diff_sum[3];

//---------------------------------------------------------------------
//   find min                      
//---------------------------------------------------------------------

assign x_change = (c + 2) % 8;
assign y_change = 2 - ((c - 25) / 8);

always_ff@(posedge clk) begin
    if(c == 28) begin
        min_val <= sum;
        min_x <= -2;
        min_y <= 2;
    end
    else if(c > 28 && (x_change >= 6 || x_change <= 2)) begin
        min_x <= (min_val > sum) ? x_change : min_x;
        min_y <= (min_val > sum) ? y_change : min_y;
        min_val <= (min_val > sum) ? sum : min_val;
    end
    else begin
        min_val <= min_val;
        min_x <= min_x;
        min_y <= min_y;
    end
end

assign out_valid = (c == 65 || c == 66) ? 1 : 0;
assign out_vector = (c == 65) ? min_x : (c == 66) ? min_y : 0; 

endmodule