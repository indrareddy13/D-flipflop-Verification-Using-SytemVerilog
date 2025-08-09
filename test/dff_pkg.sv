package dff_pkg;

    int no_of_transactions = 10; // Set the number of transactions

    // Include the files
    `include "dff_trans.sv"
    `include "dff_gen.sv"
    `include "dff_write_drv.sv"
    `include "dff_write_mon.sv"
    `include "dff_read_mon.sv"
    `include "dff_refmodel.sv"
    `include "dff_sb.sv"
    `include "dff_env.sv"
    `include "test.sv"

endpackage

