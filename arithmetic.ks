-- math_test.ks
num a;
num b;
num result;

a = 10;
b = 2;

show "--- Math Test ---";

-- Test 1: Multiplication has higher priority than Plus
-- Should be 10 + (2 * 5) = 20, NOT (10 + 2) * 5 = 60
result = a + b * 5;
show "10 + 2 * 5 = ", result;

-- Test 2: Parentheses override priority
-- Should be (10 + 2) * 5 = 60
result = (a + b) * 5;
show "(10 + 2) * 5 = ", result;

-- Test 3: Complex expression
-- 10 + 10 - 4 = 16
result = a + 20 / b - 4;
show "10 + 20 / 2 - 4 = ", result;