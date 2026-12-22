module IDC(
    // Input signals
	clk,
	rst_n,
	in_valid,
    in_id,
    // Output signals
    out_valid,
    out_legal_id
);

//---------------------------------------------------------------------
//   INPUT AND OUTPUT DECLARATION                         
//---------------------------------------------------------------------
input clk, rst_n, in_valid;
input [5:0] in_id;

output logic out_valid;
output logic out_legal_id;

//---------------------------------------------------------------------
//   LOGIC DECLARATION
//---------------------------------------------------------------------
logic [3:0] count;

logic [5:0] in_tmp;
logic [4:0] num;

logic check;
logic [3:0] sum, sum_next; 
//---------------------------------------------------------------------
//   Your design                        
//---------------------------------------------------------------------

always @(posedge clk or negedge rst_n) begin
	if (!rst_n) count <= 0;
	else count <= (in_valid) ? count + 1 : 0;
end

// assign in_tmp  = (in_valid) ? in_id : in_tmp;
always_ff@(posedge clk or negedge rst_n) begin
    if(!rst_n) in_tmp <= 0;
    else begin
        if(in_valid) begin
            in_tmp <= in_id;
        end
        else in_tmp <= 0;
    end
end

always_comb begin
    num = 0;
    if(in_valid) begin
        if(in_tmp == 0) num = 0;
        else if(in_tmp == 9) num = count;
        else if(count == 1) begin
            case(in_tmp)
                6'd10 : num = 'd1;
                6'd11 : num = 'd0;
                6'd12 : num = 'd9;
                6'd13 : num = 'd8;
                6'd14 : num = 'd7;
                6'd15 : num = 'd6;
                6'd16 : num = 'd5;
                6'd17 : num = 'd4;
                6'd18 : num = 'd3;
                6'd19 : num = 'd2;
                6'd20 : num = 'd2;
                6'd21 : num = 'd1;
                6'd22 : num = 'd0;
                6'd23 : num = 'd9;
                6'd24 : num = 'd8;
                6'd25 : num = 'd7;
                6'd26 : num = 'd6;
                6'd27 : num = 'd5;
                6'd28 : num = 'd4;
                6'd29 : num = 'd3;
                6'd30 : num = 'd3;
                6'd31 : num = 'd2;
                6'd32 : num = 'd1;
                6'd33 : num = 'd0;
                6'd34 : num = 'd9;
                6'd35 : num = 'd8;
            endcase
        end
        else if(count == 2) begin 
            num = (in_tmp == 1) ? 'd8 : 'd6;
        end
        else if(count == 3) begin 
            case(in_tmp)
                6'd1: num = 'd7;
                6'd2: num = 'd4;
                6'd3: num = 'd1;
                6'd4: num = 'd8;
                6'd5: num = 'd5;
                6'd6: num = 'd2;
                6'd7: num = 'd9;
                6'd8: num = 'd6;
            endcase
        end
        else if(count == 4) begin 
            case(in_tmp)
                6'd1: num = 'd6;
                6'd2: num = 'd2;
                6'd3: num = 'd8;
                6'd4: num = 'd4;
                6'd5: num = 'd0;
                6'd6: num = 'd6;
                6'd7: num = 'd2;
                6'd8: num = 'd8;
            endcase
        end
        else if(count == 5) begin
            num = (in_tmp[0]) ? 'd5 : 0;
        end
        else if(count == 6) begin
            case(in_tmp)
                6'd1: num = 'd4;
                6'd2: num = 'd8;
                6'd3: num = 'd2;
                6'd4: num = 'd6;
                6'd5: num = 'd0;
                6'd6: num = 'd4;
                6'd7: num = 'd8;
                6'd8: num = 'd2;
            endcase
        end
        else if(count == 7) begin
            case(in_tmp)
                6'd1: num = 'd3;
                6'd2: num = 'd6;
                6'd3: num = 'd9;
                6'd4: num = 'd2;
                6'd5: num = 'd5;
                6'd6: num = 'd8;
                6'd7: num = 'd1;
                6'd8: num = 'd4;
            endcase
        end
        else if(count == 8) begin
            case(in_tmp)
                6'd1: num = 'd2;
                6'd2: num = 'd4;
                6'd3: num = 'd6;
                6'd4: num = 'd8;
                6'd5: num = 'd0;
                6'd6: num = 'd2;
                6'd7: num = 'd4;
                6'd8: num = 'd6;
            endcase
        end
        else num = in_tmp;
    end
    else num = 0;
end

always @(posedge clk) begin
	sum_next <= sum;
end

always_comb begin
    sum = 0;
    if(in_valid) begin
        case(num + sum_next)
            'd0: sum = 'd0;
            'd1: sum = 'd1;
            'd2: sum = 'd2;
            'd3: sum = 'd3;
            'd4: sum = 'd4;
            'd5: sum = 'd5;
            'd6: sum = 'd6;
            'd7: sum = 'd7;
            'd8: sum = 'd8;
            'd9: sum = 'd9;
            'd10: sum = 'd0;
            'd11: sum = 'd1;
            'd12: sum = 'd2;
            'd13: sum = 'd3;
            'd14: sum = 'd4;
            'd15: sum = 'd5;
            'd16: sum = 'd6;
            'd17: sum = 'd7;
            'd18: sum = 'd8;
            'd19: sum = 'd9;
            // 20: sum = 0;
            default: sum = 0;
        endcase
    end
    else sum = 0;
end

// assign temp = num + sum_next + 4'b0110;
// assign sum = (in_valid) ? (temp[4]) ? temp[3:0] : num + sum_next : 0;
// if (in_valid) sum = (in_valid) ? ((num + sum_next > 10 ) ? num + sum_next - 10 : num + sum_next ) : 0;   


always_ff@(posedge clk or negedge rst_n) begin
    if(!rst_n) check <= 0;
    else begin
        if(in_valid) begin
            check <= (((sum == 0) ? 0 : (10 - sum)) == in_id) ? 1 : 0;
        end
        else check <= check;
    end
end

assign out_valid = (count == 10) ? 1 : 0;
assign out_legal_id = (count == 10) ? check : 0;

endmodule