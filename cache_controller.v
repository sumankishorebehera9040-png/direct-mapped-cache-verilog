module cache_controller #(
    parameter DATA_WIDTH = 32,
    parameter ADDR_WIDTH = 16,
    parameter CACHE_LINES = 8 // 8 lines of cache
)(
    input clk, reset,
    input cpu_req, cpu_we,
    input [ADDR_WIDTH-1:0] cpu_addr,
    input [DATA_WIDTH-1:0] cpu_wdata,
    output reg [DATA_WIDTH-1:0] cpu_rdata,
    output reg cache_hit,
    // Memory Interface (Simplified)
    output reg mem_req,
    output reg [ADDR_WIDTH-1:0] mem_addr,
    output reg [DATA_WIDTH-1:0] mem_wdata,
    input [DATA_WIDTH-1:0] mem_rdata
);
    // Cache Memory Arrays
    reg [DATA_WIDTH-1:0] data_array [0:CACHE_LINES-1];
    reg [ADDR_WIDTH-7:0] tag_array [0:CACHE_LINES-1]; // Assuming 3 bits for index
    reg valid_array [0:CACHE_LINES-1];

    wire [2:0] index = cpu_addr[4:2]; // 3 bits for 8 lines
    wire [ADDR_WIDTH-7:0] tag = cpu_addr[ADDR_WIDTH-1:5];
    wire [1:0] offset = cpu_addr[1:0]; // Ignored for word-aligned memory

    integer i;
    always @(posedge clk or posedge reset) begin
        if (reset) begin
            for(i=0; i<CACHE_LINES; i=i+1) begin
                valid_array[i] <= 0;
                tag_array[i] <= 0;
                data_array[i] <= 0;
            end
            cache_hit <= 0; mem_req <= 0;
        end else begin
            cache_hit <= 0; mem_req <= 0;
            
            if (cpu_req) begin
                // Check for Hit
                if (valid_array[index] && tag_array[index] == tag) begin
                    cache_hit <= 1;
                    if (cpu_we) data_array[index] <= cpu_wdata; // Write Hit
                    else cpu_rdata <= data_array[index];        // Read Hit
                end else begin
                    // Miss: Fetch from memory (Simulated behavior)
                    mem_req <= 1;
                    mem_addr <= cpu_addr;
                    if (mem_req) begin // Handshake
                        data_array[index] <= mem_rdata;
                        tag_array[index] <= tag;
                        valid_array[index] <= 1;
                        mem_req <= 0;
                    end
                end
            end
        end
    end
endmodule
