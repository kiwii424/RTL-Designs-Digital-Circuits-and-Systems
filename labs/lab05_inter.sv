
module inter(
  // Input signals
  input clk,
  input rst_n,
  input in_valid_1,
  input in_valid_2,
  input [6:0] data_in_1,
  input [6:0] data_in_2,
  input ready_slave1,
  input ready_slave2,
  // Output signals
  output logic valid_slave1,
  output logic valid_slave2,
  output logic [2:0] addr_out,
  output logic [2:0] value_out,
  output logic handshake_slave1,
  output logic handshake_slave2
);

parameter S_IDLE = 3'b000;
parameter S_master1 = 3'b001;
parameter S_master2 = 3'b010;
parameter S_handshake = 3'b011;
parameter S_tmp = 3'b100;


logic [0:0] in1;
logic [3:0] cur_state;
logic [3:0] state_next;
logic [6:0] data_1_in, data_2_in;


//state change
always @(posedge clk or negedge rst_n) begin
   if(!rst_n) cur_state <= S_IDLE;
   else cur_state <= state_next;  
end


//state transfer
always_comb begin
    in1 = in1;
    case(cur_state)
        S_IDLE: begin
            if(in_valid_2) begin
                state_next = 2;
            end
            else if(in_valid_1) begin 
                state_next = 1;
            end
            else begin 
                state_next = 0;
            end
            in1 = (in_valid_1) ? 1 : 0;
        end

        S_master1: begin
            in1 = 0;
            if(valid_slave1 && ready_slave1 || valid_slave2 && ready_slave2) state_next = S_handshake;
            else state_next = S_master1;
        end

        S_master2: begin
            if(valid_slave1 && ready_slave1 || valid_slave2 && ready_slave2) state_next = S_handshake;
            else state_next = S_master2;
        end

        S_handshake: begin
            if(in1) state_next = S_tmp;
            else state_next = S_IDLE;
        end

        S_tmp: begin
            state_next = S_master1;
        end

        default: begin
            in1 = 0;
            state_next = S_IDLE;
        end

    endcase
end


always @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
        data_1_in <= 0;
        data_2_in <= 0;
    end 
    else if(cur_state == S_IDLE)begin
        data_1_in <= data_in_1;
        data_2_in <= data_in_2;
    end
    else begin
        data_1_in <= data_1_in;
        data_2_in <= data_2_in;
    end
end

//state do
always @(posedge clk or negedge rst_n) begin
    if(!rst_n) begin
        valid_slave1 <= 0;
        valid_slave2 <= 0;
        addr_out <= 0;
        value_out <= 0;       
		handshake_slave1 <= 0; 
        handshake_slave2 <= 0;
    end
    else begin
        case(cur_state)
            S_IDLE : begin
                valid_slave1 <= 0;
                valid_slave2 <= 0;
                addr_out <= 0;
                value_out <= 0;       
                handshake_slave1 <= 0; 
                handshake_slave2 <= 0;
            end
            
            S_master1: begin
                addr_out <= data_1_in[5:3];
                value_out <= data_1_in[2:0];
                handshake_slave2 <= 0;
                handshake_slave1 <= 0;
                valid_slave1 <= (data_1_in[6] == 0) ? 1 : 0;
                valid_slave2 <= (data_1_in[6] == 1) ? 1 : 0;
            end
            
            S_master2 : begin
                addr_out <= data_2_in[5:3];
                value_out <= data_2_in[2:0];
                handshake_slave2 <= 0;
                handshake_slave1 <= 0;
                valid_slave1 <= (data_2_in[6] == 0) ? 1 : 0;
                valid_slave2 <= (data_2_in[6] == 1) ? 1 : 0;
            end

            S_handshake :  begin

                if (valid_slave1) begin
                    handshake_slave1 <= 1;
                    handshake_slave2 <= 0;
                end

                else if(valid_slave2)begin
                    handshake_slave1 <= 0;
                    handshake_slave2 <= 1;
                end

                else begin
                    handshake_slave2 <= 0;
                    handshake_slave1 <= 0;
                end
            end
            default : begin
                valid_slave1 <= 0;
                valid_slave2 <= 0;
                addr_out <= 0;
                value_out <= 0;
                handshake_slave1 <= 0;
                handshake_slave2 <= 0;
            end
        endcase
    end

    
end


endmodule