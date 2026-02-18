// Καρατζάς Αθανάσιος ΑΕΜ: 10514
module regfile #(parameter DATAWIDTH = 32) (

    input wire clk,       
    input wire resetn,    
    
    input wire [3:0] readReg1,
    input wire [3:0] readReg2,
    input wire [3:0] readReg3,
    input wire [3:0] readReg4,
    
    input wire [3:0] writeReg1,
    input wire [3:0] writeReg2,
    
    input wire [DATAWIDTH-1:0] writeData1,
    input wire [DATAWIDTH-1:0] writeData2,
    
    input wire write,     

    // Outputs - Read Data
    output wire [DATAWIDTH-1:0] readData1,
    output wire [DATAWIDTH-1:0] readData2,
    output wire [DATAWIDTH-1:0] readData3,
    output wire [DATAWIDTH-1:0] readData4
);

    // Εσωτερική μνήμη καταχωρητών (16 x DATAWIDTH-bit)
    
    reg [DATAWIDTH-1:0] registers [0:15];

    integer i; 


    always @(posedge clk or negedge resetn) begin
        if (!resetn) begin
            // Αρχικοποίηση όλων των καταχωρητών στην τιμή μηδέν 
            for (i = 0; i < 16; i = i + 1) begin
                registers[i] <= {DATAWIDTH{1'b0}}; 
            end
        end else if (write) begin
           
            registers[writeReg1] <= writeData1; 
            
            // Εγγραφή Θύρας 2
            registers[writeReg2] <= writeData2;
        end
    end
    
    // Έξοδος 1 (readData1)
    assign readData1 = write ? 
                       (readReg1 == writeReg1 ? writeData1 : 
                       (readReg1 == writeReg2 ? writeData2 : registers[readReg1])) : 
                       registers[readReg1];

    // Έξοδος 2 (readData2)
    assign readData2 = write ? 
                       (readReg2 == writeReg1 ? writeData1 : 
                       (readReg2 == writeReg2 ? writeData2 : registers[readReg2])) : 
                       registers[readReg2];

    // Έξοδος 3 (readData3)
    assign readData3 = write ? 
                       (readReg3 == writeReg1 ? writeData1 : 
                       (readReg3 == writeReg2 ? writeData2 : registers[readReg3])) : 
                       registers[readReg3];

    // Έξοδος 4 (readData4)
    assign readData4 = write ? 
                       (readReg4 == writeReg1 ? writeData1 : 
                       (readReg4 == writeReg2 ? writeData2 : registers[readReg4])) : 
                       registers[readReg4];

endmodule