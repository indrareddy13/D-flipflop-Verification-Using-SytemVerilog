class dff_env;

    // Virtual interfaces for D Flip-Flop
    virtual dff_if.WR_DRV wr_drv_if;
    virtual dff_if.WR_MON wr_mon_if;
    virtual dff_if.RD_MON rd_mon_if;

    // Mailboxes for communication between components
    mailbox #(dff_trans) gen2drv = new();
    mailbox #(dff_trans) mon2ref = new();
    mailbox #(dff_trans) ref2sb  = new();
    mailbox #(dff_trans) mon2sb  = new();

    // Handles for generator, driver, monitors, reference model, and scoreboard
    dff_gen         gen_h;
    dff_write_mon   wrmon_h;
    dff_write_drv   wrdrv_h;
    dff_read_mon    rdmon_h;
    dff_sb          sb_h;
    dff_refmodel    refmodel_h;

    // Constructor for the environment
    function new(virtual dff_if.WR_DRV wr_drv_if,
                 virtual dff_if.WR_MON wr_mon_if,
                 virtual dff_if.RD_MON rd_mon_if);
        this.wr_drv_if = wr_drv_if;
        this.wr_mon_if = wr_mon_if;
        this.rd_mon_if = rd_mon_if;
    endfunction

    // Build task to create instances of components
    virtual task build();
        gen_h       = new(gen2drv);
        wrdrv_h     = new(wr_drv_if, gen2drv);
        wrmon_h     = new(wr_mon_if, mon2ref);
        rdmon_h     = new(rd_mon_if, mon2sb);
        refmodel_h  = new(mon2ref, ref2sb);
        sb_h        = new(ref2sb, mon2sb);
    endtask

    // Task to reset the DUV (D flip-flop)
    virtual task reset_duv();
        begin
            @(wr_drv_if.wr_drv_cb);
                wr_drv_if.wr_drv_cb.reset <= 1'b0;
                repeat(2)
                    @(wr_drv_if.wr_drv_cb);
                wr_drv_if.wr_drv_cb.reset <= 1'b1;
        end
    endtask

    // Task to start all components
    virtual task start();
        gen_h.start();
        wrdrv_h.start();
        wrmon_h.start();
        rdmon_h.start();
        sb_h.start();
        refmodel_h.start();
    endtask

    // Task to stop execution after scoreboard completion
    virtual task stop();
        wait(sb_h.DONE.triggered);
    endtask

    // Main run task to execute the testbench
    virtual task run();
        reset_duv();
        start();
        stop();
        sb_h.report();
    endtask

endclass

