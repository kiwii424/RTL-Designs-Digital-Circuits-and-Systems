module MIPS(
    //INPUT
    clk,
    rst_n,
    in_valid,
    instruction,

    //OUTPUT
    out_valid,
    instruction_fail,
    out_0,
    out_1,
    out_2,
    out_3,
    out_4,
    out_5
);
// INPUT
input clk;
input rst_n;
input in_valid;
input [31:0] instruction;

// OUTPUT
output logic out_valid, instruction_fail;
output logic [15:0] out_0, out_1, out_2, out_3, out_4, out_5;

logic opcode, opcode_nxt;
logic [2:0] Rs, Rt;
logic err, err1, err2, err3;
logic invalid1, invalid2, invalid3;

logic [15:0] im, im_nxt, im_reg;
logic [16:0] result, result_reg;
logic [15:0] Rs_num, Rt_num, Rs_num_reg, Rt_num_reg;
logic [2:0] addr, addr_reg, addr_nxt;

logic [16:0] result0_reg, result1_reg, result2_reg, result3_reg, result4_reg, result5_reg;

//================================================================
// store input 
//================================================================
always_comb begin
	casez (instruction[31:26])
		6'b000000: err = 0;
        6'b001000: err = 0;
		default: err = 1;
	endcase
end

always_comb begin
	if(instruction[29]) im_reg = instruction[15:0];
	else im_reg = {instruction[14], instruction[12:11], instruction[10:6], instruction[5], instruction[2:0]};
end

always_ff @(posedge clk) begin : first
	if(in_valid) begin
		opcode <= instruction[29];
		Rs <= {instruction[24], instruction[22:21]};
		Rt <= {instruction[19], instruction[17:16]};
		im <= im_reg;
        err1 <= err;
	end
	else begin
		opcode <= 0;
		Rs <= 0;
		Rt <= 0;
		im <= 0;
        err1 <= 1;
	end
end
 
always_ff @(negedge rst_n, posedge clk ) begin
    if(!rst_n) begin
        invalid1 <= 0;
        invalid2 <= 0;
		invalid3 <= 0;
    end
    else begin
        invalid1 <= in_valid;
        invalid2 <= invalid1;
		invalid3 <= invalid2;
    end
end

//================================================================
// encode
//================================================================
always_comb begin
	if(Rs == addr && (!err3)) Rs_num_reg = result;
	else begin
		if(Rs[2]) begin
			if(Rs[1]) Rs_num_reg = out_4;
			else Rs_num_reg = out_2;
		end
		else if(Rs[1]) begin
			if(Rs[0]) Rs_num_reg = out_3;
			else Rs_num_reg = out_1;
		end
		else begin
			if(Rs[0]) Rs_num_reg = out_0;
			else Rs_num_reg = out_5;
		end
	// 	casez (Rs)
	// 		3'b001:		Rs_num_reg = out_0; //1
	// 		3'b010:		Rs_num_reg = out_1; //2
	// 		3'b100:		Rs_num_reg = out_2; //4
	// 		3'b011:		Rs_num_reg = out_3; //3
	// 		3'b111:		Rs_num_reg = out_4; //7
	// 		3'b000:		Rs_num_reg = out_5; //0
	// 		default:	Rs_num_reg = 0;
	// 	endcase
	end
end



always_comb begin 
	if(Rt == addr && (!err3)) Rt_num_reg = result;
	else begin
		casez (Rt)
			3'b001:		Rt_num_reg = out_0;
			3'b010:		Rt_num_reg = out_1;
			3'b100:		Rt_num_reg = out_2;
			3'b011:		Rt_num_reg = out_3;
			3'b111:		Rt_num_reg = out_4;
			3'b000:		Rt_num_reg = out_5;
			default:	Rt_num_reg = 0;
		endcase
	end
end
	

always_comb begin
	if(opcode) addr_reg = Rt;
	else addr_reg = im[11:9];
end

always_ff @(posedge clk) begin
	if(invalid1) begin
		addr_nxt <= addr_reg;
		opcode_nxt <= opcode;
		Rs_num <= Rs_num_reg;
		Rt_num <= Rt_num_reg;
		im_nxt <= im;
        err2 <= err1;
	end
	else begin
		addr_nxt <= 5;
		opcode_nxt <= 0;
		Rs_num <= 0;
		Rt_num <= 0;
		im_nxt <= 0;
        err2 <= 1;
	end
end

//================================================================
// calculate 
//================================================================

always_comb begin
	if (opcode_nxt) begin
        result_reg = Rs_num + im_nxt;	// Rt = Rs + Immediate
    end
    else begin
		casez ({im_nxt[3:0]}) //function
			4'b1000:	result_reg = Rs_num + Rt_num;				// Rd = Rs + Rt;
			4'b1100:	result_reg = Rs_num & Rt_num;				// Rd = Rs & Rt;
			4'b1101:	result_reg = Rs_num | Rt_num;				// Rd = Rs | Rt;
			4'b1111:	result_reg = ~(Rs_num | Rt_num);				// Rd = Rs nor Rt;
			4'b0000:	result_reg = Rt_num << im_nxt[8:4];				// Rd = Rt << shamt;
			4'b0010:	result_reg = Rt_num >> im_nxt[8:4];				// Rd = Rt >> shamt;
			default:	result_reg = 'x;				// no func;
		endcase
	end
end

always_ff @(posedge clk) begin
	if(invalid2) begin
		addr <= addr_nxt;
		result <= result_reg;
        err3 <= err2;
	end
	else begin
		addr <= 5;
		result <= 0;
        err3 <= 0;
	end
end
//================================================================
// output & restore 
//================================================================
assign result0_reg = (addr == 1 && (!err3) && (invalid3)) ? result : out_0;
assign result1_reg = (addr == 2 && (!err3) && (invalid3)) ? result : out_1;
assign result2_reg = (addr == 4 && (!err3) && (invalid3)) ? result : out_2;
assign result3_reg = (addr == 3 && (!err3) && (invalid3)) ? result : out_3;
assign result4_reg = (addr == 7 && (!err3) && (invalid3)) ? result : out_4;
assign result5_reg = (addr == 0 && (!err3) && (invalid3)) ? result : out_5;

always_ff @(posedge clk, negedge rst_n) begin
	if(!rst_n) begin
		out_valid <= 0;
		instruction_fail <= 0;
		out_0 <= 0;
		out_1 <= 0;
		out_2 <= 0;
		out_3 <= 0;
		out_4 <= 0;
		out_5 <= 0;
	end
	else if(err3) begin
		out_valid <= 1;
		instruction_fail <= 1;
		out_0 <= result0_reg;
		out_1 <= result1_reg;
		out_2 <= result2_reg;
		out_3 <= result3_reg;
		out_4 <= result4_reg;
		out_5 <= result5_reg;
	end
	else if(invalid3)begin
		out_valid <= 1;
		instruction_fail <= 0;
		out_0 <= result0_reg;
		out_1 <= result1_reg;
		out_2 <= result2_reg;
		out_3 <= result3_reg;
		out_4 <= result4_reg;
		out_5 <= result5_reg;
	end
    else begin
		out_valid <= 0;
		instruction_fail <= 0;
		out_0 <= 0;
		out_1 <= 0;
		out_2 <= 0;
		out_3 <= 0;
		out_4 <= 0;
		out_5 <= 0;
    end
end

endmodule