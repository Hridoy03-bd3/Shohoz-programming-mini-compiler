num n;
num fact;
num i;

show "--- Factorial Calculator ---";
show "Enter a small number (5):";
take n;

fact = 1;
i = n;

loop (i gt 0) begin
    fact = fact * i;
    i = i - 1;
end

show "Factorial of ", n, " is: ", fact;