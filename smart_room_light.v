`timescale 1ns/1ps

module smart_room_light_fsm
#(
    parameter THRESHOLD = 8'd100
)
(
    input wire clk,
    input wire rst,

    input wire [7:0] sensor_value,

    output reg light
);

    //-----------------------------------------------------
    // State Encoding
    //-----------------------------------------------------
    localparam LIGHT_OFF = 1'b0;
    localparam LIGHT_ON  = 1'b1;

    reg state;
    reg next_state;

    //-----------------------------------------------------
    // State Register
    //-----------------------------------------------------
    always @(posedge clk or posedge rst)
    begin
        if (rst)
            state <= LIGHT_OFF;
        else
            state <= next_state;
    end

    //-----------------------------------------------------
    // Next State Logic
    //-----------------------------------------------------
    always @(*)
    begin
        case(state)

            LIGHT_OFF:
            begin
                if(sensor_value < THRESHOLD)
                    next_state = LIGHT_ON;
                else
                    next_state = LIGHT_OFF;
            end

            LIGHT_ON:
            begin
                if(sensor_value >= THRESHOLD)
                    next_state = LIGHT_OFF;
                else
                    next_state = LIGHT_ON;
            end

            default:
                next_state = LIGHT_OFF;

        endcase
    end

    //-----------------------------------------------------
    // Output Logic (Moore FSM)
    //-----------------------------------------------------
    always @(*)
    begin
        case(state)

            LIGHT_OFF:
                light = 1'b0;

            LIGHT_ON:
                light = 1'b1;

            default:
                light = 1'b0;

        endcase
    end 
    
endmodule