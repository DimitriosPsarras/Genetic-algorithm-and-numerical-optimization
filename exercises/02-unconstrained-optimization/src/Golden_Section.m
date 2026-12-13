function[min] = Golden_Section(f, a, b, l)

    k = 1;  %iterations
    n = 2;  %f calls
    gamma = 0.618;   %constant

    % calculation of x_1k and x_2k
    x_1k = a + (1 - gamma)*(b - a);
    x_2k = a + gamma*(b - a);
    
    % calculates and stores f(x1_k) and f(x2_k)
    f1 = f(x_1k);
    f2 = f(x_2k);

    while b - a  >= l
        if f1 > f2
            a = x_1k;
            x_1k = x_2k;    %x_1k+1
            x_2k = a + gamma*(b - a);   %x_2k+1
            %   calculates f(x_2k+1)
            f1 = f2;
            f2 = f(x_2k);
        else
            b = x_2k;
            x_2k = x_1k;
            x_1k = a + (1 - gamma)*(b - a);
            %   calculates f(x_1k+1)
            f2 = f1;
            f1 = f(x_1k);
        end
        k = k + 1;
        n = n + 1;
    end
    min = (a + b)/2;
    
end