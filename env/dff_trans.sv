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

