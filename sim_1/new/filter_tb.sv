`timescale 1ns / 1ps

module filter_tb();

    reg                    clk_tb          ;
    reg                    rst_n_tb        ;
    reg                    fir_en_tb       ;
    reg                    tap_wr_en_tb    ;
    reg  	    [5  : 0]   tap_wr_addr_tb  ; 
    reg         [15 : 0]   tap_wr_data_tb  ; 
    wire signed [15 : 0]   sine_data       ;
    reg         [8:0]      sine_addr       ; // ADDR_WIDTH = 9
    wire signed [31 : 0]   fir_data_out_tb ;

    parameter CLK_PERIOD  = 100_000 ; //periodic time of 10kHz CLK (100us)


    //--- SineWave Instance
    SineWave #(
        .ADDR_WIDTH(9),
        .DATA_WIDTH(16)
    ) sine_gen (
        .clk    (clk_tb),
        .r_addr (sine_addr),
        .r_data (sine_data)
    );

    //--- FIR DUT Instance
    filter DUT (
        .i_fir_data_in  (sine_data)       ,
        .i_fir_en       (fir_en_tb)       ,
        .i_tap_wr_en    (tap_wr_en_tb)    ,
        .i_tap_wr_addr  (tap_wr_addr_tb)  , 
        .i_tap_wr_data  (tap_wr_data_tb)  , 
        .i_clk          (clk_tb)          ,
        .i_rst_n        (rst_n_tb)        ,
        .o_fir_data_out (fir_data_out_tb)
    );

    //--- Clock
    initial begin
        clk_tb = 1'b0;
        forever #(CLK_PERIOD/2) clk_tb = ~clk_tb;
    end

    //--- Stimulus
    initial begin
        // Reset
        rst_n_tb   = 0;
        fir_en_tb  = 0;
        tap_wr_en_tb = 0;
        sine_addr  = 0;
        #(5*CLK_PERIOD);
        rst_n_tb   = 1;
        fir_en_tb  = 1;

        // Taps clear
        tap_wr_en_tb = 1;
        for (integer i=0; i<50; i=i+1) begin
            tap_wr_addr_tb = i;
            tap_wr_data_tb = 16'd0;
            #(CLK_PERIOD);
        end
        tap_wr_en_tb = 0;

        // Play sine from memory
        repeat (512) begin
            sine_addr = sine_addr + 1;
            #(CLK_PERIOD);
        end

        #(100*CLK_PERIOD);
        $stop;
    end

endmodule
