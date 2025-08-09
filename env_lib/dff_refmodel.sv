class dff_refmodel;

    dff_trans rmdata;

    mailbox #(dff_trans) wrmon2rm;
    mailbox #(dff_trans) rm2sb;

    logic ref_q = 0;

    function new(mailbox #(dff_trans) wrmon2rm,
                 mailbox #(dff_trans) rm2sb);
        this.wrmon2rm = wrmon2rm;
        this.rm2sb = rm2sb;
    endfunction

    virtual task flip_flop_mod(dff_trans model_flip_flop);
        if (model_flip_flop.reset)
            ref_q <= 1'b0; // Reset output to 0
        else
            ref_q <= model_flip_flop.d; // Update output with input D

        $display($time, "%d -- From Ref Model", ref_q);
    endtask

    virtual task start();
        fork
            begin
                forever begin
                    wrmon2rm.get(rmdata);
                    flip_flop_mod(rmdata);
                    rmdata.q = ref_q;
                    rm2sb.put(rmdata);
                end
            end
        join_none
    endtask
endclass

