-- nested_logic.ks
num x;
num y;
x = 100;
y = 50;

show "--- Nested Logic Test ---";

-- Outer condition is TRUE
when (x gt 10) begin
    show " Start (x > 10)";
    
    -- Inner condition is FALSE
    when (y gt 100) begin
        show "FAIL: Level 2 should NOT print!";
    end

    -- Inner condition is TRUE
    when (y is 50) begin
        show " Success (y is 50)";
    end
end

-- Outer condition is FALSE
when (x lt 5) begin
    show "FAIL: Level 1 should NOT print!";
    when (y is 50) begin
        show "FAIL: Nested block in false parent ran!";
    end
end