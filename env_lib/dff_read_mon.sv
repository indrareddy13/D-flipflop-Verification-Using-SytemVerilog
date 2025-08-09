class dff_read_mon;

    virtual dff_if.RD_MON rd_mon_if;

    dff_trans rdata;
    dff_trans data2rm;
    mailbox #(dff_trans) mon2rm;

    function new(virtual dff_if.RD_MON rd_mon_if,
                 mailbox #(dff_trans) mon2rm);
        this.rd_mon_if = rd_mon_if;
        this.mon2rm = mon2rm;
        this.rdata = new;
    endfunction

    virtual task monitor();
        @(rd_mon_if.rd_mon_cb);
        begin
            rdata.q = rd_mon_if.rd_mon_cb.q;
            rdata.display("Data from Read Monitor");
        end
    endtask

    virtual task start();
        fork
            begin
                forever begin
                    monitor();
                    data2rm = new rdata;
                    mon2rm.put(data2rm);
                end
            end
        join_none
    endtask
endclass

