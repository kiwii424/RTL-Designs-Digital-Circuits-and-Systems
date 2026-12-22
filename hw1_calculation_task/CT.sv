module CT(
    // Input signals
    opcode,
	in_n0,
	in_n1,
	in_n2,
	in_n3,
	in_n4,
	in_n5,
    // Output signals
    out_n
);

//---------------------------------------------------------------------
//   INPUT AND OUTPUT DECLARATION                         
//---------------------------------------------------------------------
input [3:0] in_n0, in_n1, in_n2, in_n3, in_n4, in_n5;
input [4:0] opcode;
output logic [8:0] out_n;

//---------------------------------------------------------------------
//   LOGIC DECLARATION
//---------------------------------------------------------------------

logic [4:0] value_0, value_1, value_2, value_3, value_4, value_5;
logic [4:0] num0, num1, num2, num3, num4, num5, sum;
logic [4:0] s0, s1, s2, s3, s4, s5;

//---------------------------------------------------------------------
//   Your design                        
//---------------------------------------------------------------------

register_file r0(in_n0, value_0);
register_file r1(in_n1, value_1);
register_file r2(in_n2, value_2);
register_file r3(in_n3, value_3);
register_file r4(in_n4, value_4);
register_file r5(in_n5, value_5);

sort s(value_0, value_1, value_2, value_3, value_4, value_5, s0, s1, s2, s3, s4, s5);

always_comb begin
    case(opcode[4:3])
    2'b11 :
        {num0, num1, num2, num3, num4, num5} = {s0, s1, s2, s3, s4, s5};
    2'b10 :
        {num0, num1, num2, num3, num4, num5} = {s5, s4, s3, s2, s1, s0};
    2'b01 :
        {num0, num1, num2, num3, num4, num5} = {value_5, value_4, value_3, value_2, value_1, value_0};
    2'b00 : 
        {num0, num1, num2, num3, num4, num5} = {value_0, value_1, value_2, value_3, value_4, value_5};  
    default : begin
    end
    endcase

    case(opcode[2:0])
    3'b000 : begin
        out_n = 0;
        sum = (num0 + num1 + num2 + num3 + num4 + num5)/6;
        if(num0 >= sum) out_n = out_n + 1;
        else out_n = out_n;

        if(num1 >= sum) out_n = out_n + 1;
        else out_n = out_n;

        if(num2 >= sum) out_n = out_n + 1;
        else out_n = out_n;

        if(num3 >= sum) out_n = out_n + 1;
        else out_n = out_n;

        if(num4 >= sum) out_n = out_n + 1;
        else out_n = out_n;

        if(num5 >= sum) out_n = out_n + 1;
        else out_n = out_n;
    end
    3'b001 : out_n = num0 + num5;
    3'b010 : out_n = (num3 * num4) / 2;
    3'b011 : out_n = num0 + (num2 * 2);
    3'b100 : out_n = num1 & num2;
    3'b101 : out_n = ~num0;
    3'b110 : out_n = num3 ^ num4;
    3'b111 : out_n = num1 << 1;
    default : begin
    end
    endcase

end

endmodule


module sort(
    in0, in1, in2, in3, in4, in5,
    _out0, _out1, _out2, _out3, _out4, _out5
);

input [4:0] in0, in1, in2, in3, in4, in5;
output logic [4:0] _out0, _out1, _out2, _out3, _out4, _out5;
logic [4:0]temp[30];

comp lv0_0(in0, in1, temp[0], temp[1]);
comp lv0_1(in2, in3, temp[2], temp[3]);
comp lv0_2(in4, in5, temp[4], temp[5]);

comp lv1_0(temp[1], temp[2], temp[6], temp[7]);
comp lv1_1(temp[3], temp[4], temp[8], temp[9]);

comp lv2_0(temp[0], temp[6], temp[10], temp[11]);
comp lv2_1(temp[7], temp[8], temp[12], temp[13]);
comp lv2_2(temp[9], temp[5], temp[14], temp[15]);

comp lv3_0(temp[11], temp[12], temp[16], temp[17]);
comp lv3_1(temp[13], temp[14], temp[18], temp[19]);

comp lv4_0(temp[10], temp[16], temp[20], temp[21]);
comp lv4_1(temp[17], temp[18], temp[22], temp[23]);
comp lv4_2(temp[19], temp[15], temp[24], temp[25]);

comp lv5_0(temp[21], temp[22], temp[26], temp[27]);
comp lv5_1(temp[23], temp[24], temp[28], temp[29]);

always_comb
begin
_out0 = temp[20];
_out1 = temp[26];
_out2 = temp[27]; 
_out3 = temp[28]; 
_out4 = temp[29]; 
_out5 = temp[25]; 
end

endmodule

module comp(
    input [4:0] in_0, in_1,
    output logic [4:0] out_0, out_1
);

assign out_0 = (in_0 <= in_1) ? in_0 : in_1;
assign out_1 = (in_0 <= in_1) ? in_1 : in_0;

endmodule

//---------------------------------------------------------------------
//   Register design from TA (Do not modify, or demo fails)
//---------------------------------------------------------------------
module register_file(
    address,
    value
);
input [3:0] address;
output logic [4:0] value;

always_comb begin
    case(address)
    4'b0000:value = 5'd9;
    4'b0001:value = 5'd27;
    4'b0010:value = 5'd30;
    4'b0011:value = 5'd3;
    4'b0100:value = 5'd11;
    4'b0101:value = 5'd8;
    4'b0110:value = 5'd26;
    4'b0111:value = 5'd17;
    4'b1000:value = 5'd3;
    4'b1001:value = 5'd12;
    4'b1010:value = 5'd1;
    4'b1011:value = 5'd10;
    4'b1100:value = 5'd15;
    4'b1101:value = 5'd5;
    4'b1110:value = 5'd23;
    4'b1111:value = 5'd20;
    default: value = 0;
    endcase
end

endmodule


