module P_MUL(
    // input signals
	in_1,
	in_2,
	in_3,
	in_4,
	in_valid,
	rst_n,
	clk,
	
    // output signals
    out_valid,
	out
);

//---------------------------------------------------------------------
//   INPUT AND OUTPUT DECLARATION                         
//---------------------------------------------------------------------
input [47:0] in_1, in_2;
input [47:0] in_3, in_4;
input in_valid, rst_n, clk;
output logic out_valid;
output logic [95:0] out;

logic valid1,valid2,valid3;
logic [47:0]in_1_reg,in_2_reg,in_3_reg,in_4_reg;
logic [47:0]in1,in2,in3,in4;

logic [47:0]comp1,comp2,comp1_reg,comp2_reg;

logic [31:0]mul1,mul1_reg,mul2,mul2_reg,mul3,mul3_reg;
logic [31:0]mul4,mul4_reg,mul5,mul5_reg,mul6,mul6_reg;
logic [31:0]mul7,mul7_reg,mul8,mul8_reg,mul9,mul9_reg;

logic [95:0]out_temp;
logic out_valid_temp;


assign in1 = (in_valid) ? in_1: 0;
assign in2 = (in_valid) ? in_2: 0;
assign in3 = (in_valid) ? in_3: 0;
assign in4 = (in_valid) ? in_4: 0;
always_ff @( posedge clk,negedge rst_n ) begin
    if(!rst_n)begin
        in_1_reg <= 0;
        in_2_reg <= 0;
        in_3_reg <= 0;
        in_4_reg <= 0;

        valid1 <= 0;
        valid2 <= 0;
        valid3 <= 0;
    end
    else begin
        in_1_reg <= in1;
        in_2_reg <= in2;
        in_3_reg <= in3;
        in_4_reg <= in4;

        valid1 <= in_valid;
        valid2 <= valid1;
        valid3 <= valid2;
    end
end

always_comb begin:mux
    if(valid1)begin
        comp1 = (in_1_reg > in_2_reg) ? in_1_reg : in_2_reg;
        comp2 = (in_3_reg > in_4_reg) ? in_3_reg : in_4_reg;
    end
    else begin
        comp1 = 0;
        comp2 = 0;
    end
end

always_ff@(posedge clk, negedge rst_n) begin
    if(!rst_n) begin
        comp1_reg <= 0;
        comp2_reg <= 0;
    end
    else begin
        comp1_reg <= comp1;
        comp2_reg <= comp2;
    end
end

always_comb begin:multiple
    if(valid2)begin
        mul1 = comp1_reg[15:0]*comp2_reg[15:0];
        mul2 = comp1_reg[31:16]*comp2_reg[15:0];
        mul3 = comp1_reg[47:32]*comp2_reg[15:0];

        mul4 = comp1_reg[15:0]*comp2_reg[31:16];
        mul5 = comp1_reg[31:16]*comp2_reg[31:16];
        mul6 = comp1_reg[47:32]*comp2_reg[31:16];
        
        mul7 = comp1_reg[15:0]*comp2_reg[47:32];
        mul8 = comp1_reg[31:16]*comp2_reg[47:32];
        mul9 = comp1_reg[47:32]*comp2_reg[47:32];
    end
    else begin
        mul1 = 0;
        mul2 = 0;
        mul3 = 0;
        mul4 = 0;
        mul5 = 0;
        mul6 = 0;
        mul7 = 0;
        mul8 = 0;
        mul9 = 0;
    end
end

always_ff@(posedge clk, negedge rst_n) begin
    if(!rst_n) begin
        mul1_reg <= 0;
        mul2_reg <= 0;
        mul3_reg <= 0;
        mul4_reg <= 0;
        mul5_reg <= 0;
        mul6_reg <= 0;
        mul7_reg <= 0;
        mul8_reg <= 0;
        mul9_reg <= 0;
    end
    else begin
        mul1_reg <= mul1;
        mul2_reg <= mul2;
        mul3_reg <= mul3;
        mul4_reg <= mul4;
        mul5_reg <= mul5;
        mul6_reg <= mul6;
        mul7_reg <= mul7;
        mul8_reg <= mul8;
        mul9_reg <= mul9;
    end
end

assign out_valid_temp = (valid3) ? 1 : 0;
always_comb begin : adder
    if(valid3)begin
        out_temp = (mul1_reg)+(mul2_reg<<16)+(mul3_reg<<32)+
                 (mul4_reg<<16)+(mul5_reg<<32)+(mul6_reg<<48)+
                 (mul7_reg<<32)+(mul8_reg<<48)+(mul9_reg<<64);
    end
    else begin
        out_temp = 0;
    end
end

always_ff @( posedge clk, negedge rst_n ) begin :output1
    if(!rst_n)begin
        out <= 0;
        out_valid <= 0;
    end
    else begin
        out <= out_temp;
        out_valid <= out_valid_temp;
    end
end



endmodule