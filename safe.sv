//DFF Project verification using SV TB Environment

//d_flip_flop.v (rtl)

module d_flip_flop (
    input clock,
    input reset,
    input d,
    output reg q
);

// Synchronous process for D flip-flop
always @(posedge clock or posedge reset) begin
    if (reset)
        q <= 1'b0; // Reset output to 0
    else
        q <= d; // Update output with input D
end

endmodule


//dff_trans.sv (transaction )

class dff_trans;
    rand bit reset;
    rand bit d;

    logic q;

    // Constraints
    constraint RESET {reset dist {1:=15, 0:=85};}

    virtual function void display(input string s);
        $display("----------%s----------", s);
        $display("reset : %0d", reset);
        $display("D : %0d", d);
        $display("Q : %0d", q);
        $display("----------------------");
    endfunction
endclass


//dff_if.sv

interface dff_if(input bit clock);
    logic d;
    logic reset;
    logic q;

    // Write driver clocking block
    clocking wr_drv_cb @(posedge clock);
        default input #1 output #1;
        output d;
        output reset;
    endclocking

    // Write monitor clocking block
    clocking wr_mon_cb @(posedge clock);
        default input #1 output #1;
        input d;
        input reset;
    endclocking

    // Read monitor clocking block
    clocking rd_mon_cb @(posedge clock);
        default input #1 output #1;
        input q;
    endclocking

    // Modport for write driver
    modport WR_DRV(clocking wr_drv_cb);

    // Modport for write monitor
    modport WR_MON(clocking wr_mon_cb);

    // Modport for read monitor
    modport RD_MON(clocking rd_mon_cb);

endinterface


//dff_gen.sv (generator)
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

//dff_write_drv.sv(write driver)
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

//dff_write_mon.sv(write monitor)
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

//dff_read_mon.sv(read monitor)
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

//dff_refmodel.sv(reference model)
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

//dff_sb.sv(scoreboard)
class dff_sb;

    event DONE;

    dff_trans r_data;
    dff_trans sb_data;
    dff_trans cov_data;

    int ref_data, rm_data, data_verified;

    mailbox #(dff_trans) ref2sb;
    mailbox #(dff_trans) rdm2sb;

    // Combined coverage for individual signals and cross coverage
    covergroup mem_coverage;
        option.per_instance = 1;

        // Coverpoints for individual signals
        coverpoint cov_data.d {
            bins LOW = {0};         // D input LOW
            bins HIGH = {1};        // D input HIGH
        }

        coverpoint cov_data.reset {
            bins LOW = {0};         // Reset signal LOW
            bins HIGH = {1};        // Reset signal HIGH
        }

        coverpoint cov_data.q {
            bins LOW = {0};         // Q output LOW
            bins MID = {1};         // Q output HIGH
        }

        // Cross coverage between D input and Q output
        cross cov_data.d, cov_data.q;
    endgroup

    function new(mailbox #(dff_trans) ref2sb,
                 mailbox #(dff_trans) rdm2sb);
        this.ref2sb = ref2sb;
        this.rdm2sb = rdm2sb;
        mem_coverage = new(); // Instantiate the coverage group
    endfunction

    virtual task check(dff_trans rdata);
        if (r_data.q == rdata.q)
            $display("Output matches");
        else
            $display("Output not matching");

        cov_data = r_data; // Assign r_data to cov_data for coverage
        mem_coverage.sample(); // Sample the coverage

        data_verified++;

        if (data_verified >= no_of_transactions) begin
            -> DONE;
        end
    endtask

    virtual task start();
        fork
            forever begin
                ref2sb.get(r_data);
                ref_data++;

                rdm2sb.get(sb_data);
                rm_data++;

                check(sb_data);
            end
        join_none
    endtask

    virtual function void report();
        $display("----------SCOREBOARD REPORT-----------");
        $display("Data Expected = %0d, Data Generated = %0d, Data Verified = %0d", ref_data, rm_data, data_verified);
        $display("-------------------------------------");
    endfunction
endclass

//dff_env.sv(environment)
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

//test.sv(test)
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

//dff_pkg.sv(package)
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

//top.sv(top)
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


//write a make file


// files organization is 
// 	env env_lib rtl sim test
//
// 	env -> dff_trans.sv
//
// 	env_lib -> dff_if.sv, dff_gen.sv, dff_write_drv.sv, dff_write_mon.sv,
// 	dff_read_mon.sv, dff_refmodel.sv, dff_sb.sv, dff_env.sv
//
// 	rtl-> d_flip_flop.v
//
// 	sim -> Makefile
//
// 	test -> dff_pkg.sv, test.sv, top.sv
