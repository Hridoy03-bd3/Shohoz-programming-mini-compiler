num x;

-- Test Greater Than
x = 50;
when (x gt 20) begin
    show("50 is greater than 20");
end

-- Test Less Than (Should not print)
when (x lt 10) begin
    show("Error: This should not run");
end

-- Test Equality
x = 100;
when (x is 100) begin
    show("Value is 100");
end