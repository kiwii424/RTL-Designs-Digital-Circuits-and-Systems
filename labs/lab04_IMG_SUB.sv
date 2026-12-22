module IMG_SUB(
  // Input signals
	clk,
	rst_n,
  in_valid,
  in_image,
  // Output signals
  out_valid,
	out_diff
);

//---------------------------------------------------------------------
//   INPUT AND OUTPUT DECLARATION                         
//---------------------------------------------------------------------
input clk, rst_n ;
input in_valid ;
input [3:0] in_image ;
output logic out_valid ;
output logic [3:0] out_diff ;
 
//---------------------------------------------------------------------
//   LOGIC DECLARATION
//---------------------------------------------------------------------

logic [4:0] count_in;
logic [3:0] count_out, image[20], out_data[9];
//---------------------------------------------------------------------
//   Your design                        
//---------------------------------------------------------------------


always_ff @(posedge clk , negedge rst_n) begin
  if(!rst_n)begin
      out_valid <= 0;
      out_diff <= 0;
      count_in <= 0;
      count_out <= 0;
	end 
  else begin
    if(in_valid) begin
      count_in <= count_in + 1;
      image[count_in] <= in_image;
    end

    if(count_in == 18) begin
      out_valid <= 1;
      count_out <= count_out + 1;
      if(count_out < 9) begin
        out_diff <= out_data[count_out];
      end
      else begin
        out_valid <= 0;
        out_diff <= 0;
        count_in <= 0;
        count_out <= 0;
      end
    end
  end
end

always_comb begin
  out_data[8] = image[8] - image[17];
  out_data[7] = image[7] - image[16];
  out_data[6] = image[6] - image[15];
  out_data[5] = image[5] - image[14];
  out_data[4] = image[4] - image[13];
  out_data[3] = image[3] - image[12];
  out_data[2] = image[2] - image[11];
  out_data[1] = image[1] - image[10];
  out_data[0] = image[0] - image[9];
end

endmodule