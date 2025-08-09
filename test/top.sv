module top();

    // Import the package containing all the necessary classes
    import dff_pkg::*;

    bit clock;

    // Instantiate the interface
    dff_if DUV_IF(clock);

    test t_h; // Test handle

    // Instantiate the DUV (Device Under Verification)
    d_flip_flop DUV (
        .clock(clock),
        .reset(DUV_IF.reset),
        .d(DUV_IF.d),
        .q(DUV_IF.q)
    );

    // Generate the clock
    initial begin
        clock = 0;
        forever #5 clock = ~clock; // Clock period of 10 time units
    end

    initial begin
        `ifdef VCS
            $fsdbDumpvars(0, top);
        `endif

        // Create the objects for different test cases and pass the interface instances as arguments
        // Call the virtual task build and virtual task run       
        if ($test$plusargs("TEST1")) begin
            t_h = new(DUV_IF, DUV_IF, DUV_IF); // Pass interface instances
            no_of_transactions = 500; // Set the number of transactions
            t_h.start(); // Build the test & Run the start
            $finish; // End simulation
        end
    end

endmodule

