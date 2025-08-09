interface dff_if(input bit clock);
    logic d;
    logic reset;
    logic q;

    // Write driver clocking block
    clocking wr_drv_cb @(posedge clock);
        default input #1 output #0;
        output d;
        output reset;
    endclocking

    // Write monitor clocking block
    clocking wr_mon_cb @(posedge clock);
        default input #1 output #0;
        input d;
        input reset;
    endclocking

    // Read monitor clocking block
    clocking rd_mon_cb @(posedge clock);
        default input #1 output #0;
        input q;
    endclocking

    // Modport for write driver
    modport WR_DRV(clocking wr_drv_cb);

    // Modport for write monitor
    modport WR_MON(clocking wr_mon_cb);

    // Modport for read monitor
    modport RD_MON(clocking rd_mon_cb);

endinterface

