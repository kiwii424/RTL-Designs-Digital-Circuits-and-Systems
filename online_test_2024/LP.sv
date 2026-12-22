module LP(
    // Input signals
	clk,
	rst_n,
	in_valid,
    in_a1,
	in_a2,
	in_b,
    // Output signals
    out_valid,
    out_max_value
);

//---------------------------------------------------------------------
//   INPUT AND OUTPUT DECLARATION                         
//---------------------------------------------------------------------
input clk, rst_n, in_valid;
input signed [5:0] in_a1,in_a2;
input signed [11:0] in_b;

output logic out_valid;
output logic signed [11:0] out_max_value;

//---------------------------------------------------------------------
//   LOGIC DECLARATION
//---------------------------------------------------------------------

logic [2:0] count, count_tmp;
logic signed [5:0] a1, a2, c1, c2;
logic signed [11:0] max, max1, max2, max3, max_tmp;
logic signed [11:0] max_tmp1, max_tmp2, max_tmp3, max_tmp4, _max_tmp1, _max_tmp2, _max_tmp3, _max_tmp4, max_temp1, max_temp2, max_temp3, max_temp4;
logic signed [11:0] temp11, temp12, temp21, temp22, temp31, temp32, temp41, temp42, b;
logic signed [5:0] up, down, right, left, up_tmp, down_tmp, right_tmp, left_tmp, x1, x2, x3, x4, y1, y2, y3, x_tmp, y_tmp ;
logic signed [5:0] con_x1, con_x2, con_x3, con_x4;
logic signed [5:0] con_x1_tmp, con_x2_tmp, con_x3_tmp, con_x4_tmp;
logic signed [11:0] con_b1, con_b2, con_b1_tmp, con_b2_tmp;
logic tech1, tech2, tech3, tech4;

typedef enum logic[2:0] {S_idle, S_bound, S_check, S_wait, S_out} state;
state curr, next; 
//---------------------------------------------------------------------
//   Your design                        
//---------------------------------------------------------------------

always_ff @(posedge clk, negedge rst_n ) begin 
    if(!rst_n) begin
        curr <= S_idle;
    end
    else begin
        curr <= next;
    end
end

always_comb begin
    case(curr) 
        S_idle: begin
            if(in_valid) next = S_wait;
            else next = S_idle;
        end

        S_bound: begin
            if(count == 5) next = S_wait;
            else next = S_bound;
        end

        S_wait: begin
            if(in_valid) next = S_bound;
            else next = S_check;
        end

        S_check: begin
            if(x4 == left && y3 == down) next = S_out;
            else next = S_check;
        end

        S_out: begin
            next = S_idle;
        end

        default: begin
            next = S_idle;
        end
    endcase
end

always_ff @(posedge clk, negedge rst_n ) begin 
    if(!rst_n) begin
        out_max_value <= 0;
        out_valid <= 0;
    end
    else if(curr == S_out)begin
        out_max_value <= max;
        out_valid <= 1;
    end
    else begin
        out_max_value <= 0;
        out_valid <= 0;
    end
end

assign count_tmp = (curr == S_bound) ? count + 1 : 0;
always_ff @(posedge clk, negedge rst_n ) begin 
    if(!rst_n) begin
        count <= 0;
    end
    else begin
        count <= count_tmp;
    end
end

always_comb begin 
    up_tmp = up;
    down_tmp = down;
    right_tmp = right;
    left_tmp = left;
    con_x1_tmp = con_x1;
    con_x2_tmp = con_x2;
    con_x3_tmp = con_x3;
    con_x4_tmp = con_x4;    
    con_b1_tmp = con_b1;
    con_b2_tmp = con_b2;
    if(curr == S_bound) begin
         if(a1 == 0 || a2 == 0) begin
            up_tmp = (a2 == 1) ? b : up;
            right_tmp = (a1 == 1) ? b : right;
            down_tmp = (a2 == -1) ? (-b) : down;
            left_tmp = (a1 == -1) ? (-b) : left;
        end
        else begin
            if(con_x1 == 0 && con_x2 == 0) begin
                con_x1_tmp = a1;
                con_x2_tmp = a2;
                con_b1_tmp = b;
            end
            else begin
                if(con_x1 != 0 && con_x2 != 0) begin
                    con_x3_tmp = a1;
                    con_x4_tmp = a2;
                    con_b2_tmp = b;
                end
                else begin
                    con_x1_tmp = a1;
                    con_x2_tmp = a2;
                    con_b1_tmp = b;
                end
            end
        end
    end
end

always_ff @( posedge clk) begin 
    if(curr == S_check)begin
        x1 <= x_tmp;
        x2 <= (x_tmp - 1 < left) ? x_tmp : x_tmp - 1;
        x3 <= (x_tmp - 2 < left) ? (x_tmp - 1 < left) ? x_tmp : (x_tmp - 1) : (x_tmp - 2);
        x4 <= (x_tmp - 3 < left) ? (x_tmp - 2 < left) ? (x_tmp - 1 < left) ? x_tmp : (x_tmp - 1) : (x_tmp - 2) : (x_tmp - 3);
        y1 <= y_tmp;
        y2 <= (y_tmp - 1 < down) ? y_tmp : y_tmp - 1;
        y3 <= (y_tmp - 2 < down) ? (y_tmp - 1 < down) ? y_tmp : y_tmp - 1 : y_tmp - 2;
    end
    else if(curr == S_wait)begin
        x1 <= right;
        x2 <= right - 1;
        x3 <= (right - 2 < left) ? right - 1 : right - 2;
        x4 <= (right - 3 < left) ? (right - 2 < left) ? right - 1 : right - 2 : right - 3;
        y1 <= up;
        y2 <= up - 1;
        y3 <= (up - 2 < down) ? up - 1 : up - 2;
    end
    else begin
        x1 <= 0;
        x2 <= 0;
        x3 <= 0;
        x4 <= 0;
        y1 <= 0;
        y2 <= 0;
        y3 <= 0;
    end
end

assign x_tmp = (curr == S_check) ? (y3 < (down + 1)) ? x1 - 4 : x1 : 0;
assign y_tmp = (curr == S_check) ? (y3 < (down + 1)) ? up : y1 - 3 : 0;

assign temp11 = (con_x1*x1);
assign temp12 = (con_x3*x1);

assign temp21 = (con_x1*x2);
assign temp22 = (con_x3*x2);

assign temp31 = (con_x1*x3);
assign temp32 = (con_x3*x3);

assign temp41 = (con_x1*x4);
assign temp42 = (con_x3*x4);

always_comb begin
    max_tmp1 = max;   _max_tmp1 = max;   max_temp1 = max;
    max_tmp2 = max;   _max_tmp2 = max;   max_temp2 = max;
    max_tmp3 = max;   _max_tmp3 = max;   max_temp3 = max;
    max_tmp4 = max;   _max_tmp4 = max;   max_temp4 = max;
    max1 = max;
    max2 = max;
    max3 = max;
    max_tmp = max;
    if(curr == S_check) begin
        max_tmp1 = max;   _max_tmp1 = max;   max_temp1 = max;
        max_tmp2 = max;   _max_tmp2 = max;   max_temp2 = max;
        max_tmp3 = max;   _max_tmp3 = max;   max_temp3 = max;
        max_tmp4 = max;   _max_tmp4 = max;   max_temp4 = max;

        if((temp11 <= (con_b1 - con_x2*y1)) && temp12 <= (con_b2 - con_x4*y1)) max_tmp1 = (c1*x1 + c2*y1);
        if((temp21 <= (con_b1 - con_x2*y1)) && temp22 <= (con_b2 - con_x4*y1)) max_tmp2 = (c1*x2 + c2*y1);
        if((temp31 <= (con_b1 - con_x2*y1)) && temp32 <= (con_b2 - con_x4*y1)) max_tmp3 = (c1*x3 + c2*y1);
        if((temp41 <= (con_b1 - con_x2*y1)) && temp42 <= (con_b2 - con_x4*y1)) max_tmp4 = (c1*x4 + c2*y1);

        if((temp11 <= (con_b1 - con_x2*y2)) && temp12 <= (con_b2 - con_x4*y2)) _max_tmp1 = (c1*x1 + c2*y2);
        if((temp21 <= (con_b1 - con_x2*y2)) && temp22 <= (con_b2 - con_x4*y2)) _max_tmp2 = (c1*x2 + c2*y2);
        if((temp31 <= (con_b1 - con_x2*y2)) && temp32 <= (con_b2 - con_x4*y2)) _max_tmp3 = (c1*x3 + c2*y2);
        if((temp41 <= (con_b1 - con_x2*y2)) && temp42 <= (con_b2 - con_x4*y2)) _max_tmp4 = (c1*x4 + c2*y2);

        if((temp11 <= (con_b1 - con_x2*y3)) && temp12 <= (con_b2 - con_x4*y3)) max_temp1 = (c1*x1 + c2*y3);
        if((temp21 <= (con_b1 - con_x2*y3)) && temp22 <= (con_b2 - con_x4*y3)) max_temp2 = (c1*x2 + c2*y3);
        if((temp31 <= (con_b1 - con_x2*y3)) && temp32 <= (con_b2 - con_x4*y3)) max_temp3 = (c1*x3 + c2*y3);
        if((temp41 <= (con_b1 - con_x2*y3)) && temp42 <= (con_b2 - con_x4*y3)) max_temp4 = (c1*x4 + c2*y3);


        max1 = (max_tmp4 >= max_tmp1 && max_tmp4 >= max_tmp2 && max_tmp4 >= max_tmp3) ? max_tmp4 :
                (max_tmp3 >= max_tmp2 && max_tmp3 >= max_tmp1 && max_tmp3 >= max_tmp4) ? max_tmp3 : 
                (max_tmp2 >= max_tmp1 && max_tmp2 >= max_tmp3 && max_tmp2 >= max_tmp4) ? max_tmp2 : max_tmp1;

        max2 = (_max_tmp4 >= _max_tmp1 && _max_tmp4 >= _max_tmp2 && _max_tmp4 >= _max_tmp3) ? _max_tmp4 :
                (_max_tmp3 >= _max_tmp2 && _max_tmp3 >= _max_tmp1 && _max_tmp3 >= _max_tmp4) ? _max_tmp3 : 
                (_max_tmp2 >= _max_tmp1 && _max_tmp2 >= _max_tmp3 && _max_tmp2 >= _max_tmp4) ? _max_tmp2 : _max_tmp1;

        max3 = (max_temp4 >= max_temp1 && max_temp4 >= max_temp2 && max_temp4 >= max_temp3) ? max_temp4 :
                (max_temp3 >= max_temp2 && max_temp3 >= max_temp1 && max_temp3 >= max_temp4) ? max_temp3 : 
                (max_temp2 >= max_temp1 && max_temp2 >= max_temp3 && max_temp2 >= max_temp4) ? max_temp2 : max_temp1;

        max_tmp = (max >= max1 && max >= max2 && max >= max3) ? max : 
                    (max1 >= max2 && max1 >= max3) ? max1 : 
                    (max2 >= max1 && max2 >= max3) ? max2 : max3;
    end
end

always_ff @( posedge clk) begin
    if(curr == S_idle) begin
        up <= 0;
        down <= 0;   
        left <= 0;
        right <= 0; 
        con_x1 <= 0;
        con_x2 <= 0;    
        con_x3 <= 0;    
        con_x4 <= 0;    
        con_b1 <= 0;    
        con_b2 <= 0;    
        max <= 'b100000000001;
    end
    else if(curr == S_bound) begin
        up <= up_tmp;
        down <= down_tmp;   
        left <= left_tmp;
        right <= right_tmp; 
        con_x1 <= con_x1_tmp;
        con_x2 <= con_x2_tmp;   
        con_x3 <= con_x3_tmp;   
        con_x4 <= con_x4_tmp;   
        con_b1 <= con_b1_tmp;   
        con_b2 <= con_b2_tmp;
        max <= 'b100000000001;
    end
    else begin
        up <= up;
        down <= down;   
        left <= left;
        right <= right; 
        con_x1 <= con_x1;
        con_x2 <= con_x2;   
        con_x3 <= con_x3;   
        con_x4 <= con_x4;   
        con_b1 <= con_b1;   
        con_b2 <= con_b2;
        max <= max_tmp;
    end
end

always_ff @( posedge clk) begin 
    if(curr == S_idle && in_valid)begin
        c1 <= in_a1;
        c2 <= in_a2;
        a1 <= 0;
        a2 <= 0;
        b <= 0;
    end
    else begin
        c1 <= c1;
        c2 <= c2;
        a1 <= in_a1;
        a2 <= in_a2;
        b <= in_b;
    end
end


endmodule