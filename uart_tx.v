//Final specifications
//Clock       : 100 MHz
//Baud Rate   : 9600 baud
//Data        : 8 bits
//Start       : 1 bit
//Stop        : 1 bit
//Frame       : 10 bits
//Data Order  : LSB first
//Idle Tx     : HIGH
//BAUD_COUNT  : 10417




`timescale 1ns / 1ps


module uart_tx (
    input        clk,
    input        rst,
    input        enable,
    input  [7:0] din,
    output       tx
);

    wire [7:0] hold_data;
    wire       tx_en;


    baud_rate_generator baud_gen (
        .clk    (clk),
        .rst    (rst),
        .enable (enable),
        .tx_en  (tx_en)
    );
    
    transmit_hold_register hold_reg (
        .clk     (clk),
        .rst     (rst),
        .enable  (enable),
        .din     (din),
        .data_out(hold_data)
    );


    piso_transmitter piso (
        .clk           (clk),
        .rst           (rst),
        .tx_en         (tx_en),
        .parallel_data (hold_data),
        .tx            (tx)
    );

endmodule
module baud_rate_generator (
    input      clk,
    input      rst,
    input      enable,
    output reg tx_en
);

    parameter BAUD_COUNT = 10417;

    reg [13:0] count;

    always @(posedge clk) begin

        if (rst) begin
            count <= 0;
            tx_en <= 0;
        end

        else if (!enable) begin
            count <= 0;
            tx_en <= 0;
        end

        else begin

            if (count == BAUD_COUNT - 1) begin
                count <= 0;
                tx_en <= 1;
            end

            else begin
                count <= count + 1;
                tx_en <= 0;
            end


        end

    end
endmodule

module transmit_hold_register (
    input        clk,
    input        rst,
    input        enable,
    input  [7:0] din,
    output reg [7:0] data_out
);

    always @(posedge clk) begin

        if (rst)
            data_out <= 8'b0;

        else if (enable)
            data_out <= din;

    end

endmodule

module piso_transmitter (
    input        clk,
    input        rst,
    input        tx_en,
    input  [7:0] parallel_data,
    output       tx
);

    reg [9:0] piso_reg;
    reg [3:0] bit_count;
    reg       transmitting;

 
    assign tx = transmitting ? piso_reg[0] : 1'b1;

    always @(posedge clk) begin

        if (rst) begin
            piso_reg     <= 10'b1111111111;
            bit_count    <= 0;
            transmitting <= 0;
        end

        else if (tx_en) begin

         
            if (!transmitting) begin

                
                piso_reg <= {1'b1, parallel_data, 1'b0};

                bit_count    <= 0;
                transmitting <= 1;

            end

           
            else begin

                piso_reg <= {1'b1, piso_reg[9:1]};

                if (bit_count == 8) begin
                    bit_count    <= 0;
                    transmitting <= 0;
                end

                else begin
                    bit_count <= bit_count + 1;
                end

            end

        end

    end

endmodule
