class dff_gen;

    dff_trans gendata1;
    dff_trans gendata2;

    mailbox #(dff_trans) gen2drv;

    function new(mailbox #(dff_trans) gen2drv);
        this.gen2drv = gen2drv;
        gendata1 = new;
    endfunction

    virtual task start;
        fork
            begin
                for (int i = 0; i < no_of_transactions; i++) begin	
                    assert(gendata1.randomize()); // Randomize D and reset
                    gendata2=new gendata1;
		    gen2drv.put(gendata2);
                end
            end
        join_none
    endtask
endclass

