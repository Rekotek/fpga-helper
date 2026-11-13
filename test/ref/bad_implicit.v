// Опечатка в имени: ledd вместо led. Verilog молча создаёт новый провод.
module top (input wire a, output wire [5:0] led);
    wire [5:0] f = {6{a}};
    assign ledd = ~f;
endmodule
