class dff_write_drv;

    virtual dff_if.WR_DRV wr_drv_if;

    dff_trans data2duv;
    mailbox #(dff_trans) gen2drv;

    function new(virtual dff_if.WR_DRV wr_drv_if,
                 mailbox #(dff_trans) gen2drv);
        this.wr_drv_if = wr_drv_if;
        this.gen2drv = gen2drv;
    endfunction

    virtual task drive;
        @(wr_drv_if.wr_drv_cb);
        wr_drv_if.wr_drv_cb.d <= data2duv.d;
        wr_drv_if.wr_drv_cb.reset <= data2duv.reset;
    endtask

    virtual task start;
        fork
            begin
                forever begin
                    gen2drv.get(data2duv);
                    drive();
                end
            end
        join_none
    endtask
endclass

