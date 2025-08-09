class dff_write_mon;

    virtual dff_if.WR_MON wr_mon_if;

    dff_trans wrdata;
    dff_trans data2rm;
    mailbox #(dff_trans) mon2rm;

    function new(virtual dff_if.WR_MON wr_mon_if,
                 mailbox #(dff_trans) mon2rm);
        this.wr_mon_if = wr_mon_if;
        this.mon2rm = mon2rm;
        this.wrdata = new;
    endfunction

    virtual task monitor();
        @(wr_mon_if.wr_mon_cb);
        begin
            wrdata.d = wr_mon_if.wr_mon_cb.d;
            wrdata.reset = wr_mon_if.wr_mon_cb.reset;
            wrdata.display("Data from Write Monitor");
        end
    endtask

    virtual task start();
        fork
            begin
                forever begin
                    monitor();
                    data2rm = new wrdata;
                    mon2rm.put(data2rm);
                end
            end
        join_none
    endtask
endclass

