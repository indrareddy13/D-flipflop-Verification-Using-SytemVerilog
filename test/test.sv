class test;

    // Virtual interface 
    virtual dff_if.WR_DRV wr_drv_if;
    virtual dff_if.WR_MON wr_mon_if;
    virtual dff_if.RD_MON rd_mon_if;

    // Env Handle
    dff_env env_h;

    // Constructor
    function new(virtual dff_if.WR_DRV wr_drv_if,
                 virtual dff_if.WR_MON wr_mon_if,
                 virtual dff_if.RD_MON rd_mon_if);
        this.wr_drv_if = wr_drv_if;
        this.wr_mon_if = wr_mon_if;
        this.rd_mon_if = rd_mon_if;

        env_h = new(wr_drv_if, wr_mon_if, rd_mon_if);
    endfunction

    virtual task start();
	env_h.build();
        env_h.run();
    endtask

endclass

