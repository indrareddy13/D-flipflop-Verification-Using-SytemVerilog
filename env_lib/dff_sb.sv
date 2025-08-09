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

