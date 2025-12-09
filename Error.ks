num val;

show("--- Testing Error Handling ---");

-- Trigger Division by Zero Error
val = 100 / 0;

-- Verify the compiler recovers (it sets value to 0 on error)
show("Value after error:");
show(val);