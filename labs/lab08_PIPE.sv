module PIPE(
  // Input signals
  clk,
  rst_n,
  in_valid,
  in_1,
  in_2,
  in_3,
  in_4,
  mode,
  // Output signals
  out_valid,
  out_value
);

//---------------------------------------------------------------------
//   PORT DECLARATION
//---------------------------------------------------------------------
input  logic clk,rst_n,in_valid;
input  logic [5:0]in_1,in_2,in_3,in_4;
input  logic [1:0] mode;

output logic out_valid;

output logic [26:0]out_value;

logic [5:0] in1, in2, in3, in4, in3_tmp, in4_tmp;
logic [1:0] inmode, inmode_tmp;
logic [30:0] out_tmp, count, out_tmp_tmp;
logic [30:0] mul1, mul2, mul1_tmp, mul2_tmp;
logic valid1, valid2, valid3;
//---------------------------------------------------------------------
//   Design
//---------------------------------------------------------------------

always_ff @( posedge clk, negedge rst_n ) begin 
  if(!rst_n) begin
    in1 <= 0;
    in2 <= 0;
    in4_tmp <= 0;
    in3_tmp <= 0;
    inmode_tmp <= 0;
  end
  else if(in_valid) begin
    in1 <= in_1;
    in2 <= in_2;
    in3_tmp <= in_3;
    in4_tmp <= in_4;
    inmode_tmp <= mode;

  end
  else begin
    in1 <= in_1;
    in2 <= in_2;
    in3_tmp <= in_3;
    in4_tmp <= in_4;
    inmode_tmp <= mode;

  end
end

always_ff@( posedge clk,negedge rst_n ) begin
    if(!rst_n)begin
        valid1 <= 0;
        valid2 <= 0;
        valid3 <= 0;
    end
    else begin
        valid1 <= in_valid;
        valid2 <= valid1;
        valid3 <= valid2;
    end
end

always_comb begin
  if(valid1) begin
    mul1_tmp = in1 * in2;
    mul2_tmp = in3_tmp * in4_tmp;
  end
  else begin
    mul1_tmp = 0;
    mul2_tmp = 0;
  end
end

always_ff@( posedge clk,negedge rst_n ) begin
    if(!rst_n)begin
        mul1 <= 0;
        mul2 <= 0;
        in3 <= 0;
        in4 <= 0;
        inmode <= 0;
    end
    else begin
        mul1 <= mul1_tmp;
        mul2 <= mul2_tmp;
        in3 <= in3_tmp;
        in4 <= in4_tmp;
        inmode <= inmode_tmp;
    end
end

always_comb begin
  if(valid2) begin
    case(inmode) 
      0: begin 
        out_tmp = mul1;
      end

      1: begin
        out_tmp = in3 + in4;
      end

      2: begin
        out_tmp = mul1 * mul2;
      end

      default : begin
        out_tmp = 0;
      end

    endcase
  end
  else out_tmp = 0;
end


always_ff@(posedge clk, negedge rst_n) begin
  if(!rst_n) out_tmp_tmp <= 0;
  else if(valid2) out_tmp_tmp <= out_tmp;
  else out_tmp_tmp <= 0;
end


always_ff @( posedge clk, negedge rst_n ) begin
  if(!rst_n) begin
    out_valid <= 0;
    out_value <= 0;
  end
  else if(valid3)begin
    out_valid <= 1;
    out_value <= out_tmp_tmp;
  end
  else begin
    out_valid <= 0;
    out_value <= 0;
  end 
  
end







endmodule
