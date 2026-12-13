%%
% functions

f1 =@(x) 5^x + (2 - cos(x))^2;

f2 =@(x) (x - 1)^2 + exp(x - 5)*sin(x + 3);

f3 =@(x) exp(-3*x) - (sin(x - 2) - 2)^2;

functions = {f1, f2, f3};

functions_labels = {'5^x + (2 - cos(x))^2',;
    '(x - 1)^2 + exp(x - 5)*sin(x + 3)',;
    'exp(-3*x) - (sin(x - 2) - 2)^2'
    };
%%
%Task1

% Arrays for storage
n1Data = [];    % number of f1 evaluations
n2Data = [];    % number of f2 evaluations
n3Data = [];    % number of f3 evaluations
lData = []; 

for l = 0.001:0.001:0.02
    [n1] = dichotomous_method_derivatives(f1, -1, 3, l);
    [n2] = dichotomous_method_derivatives(f2, -1, 3, l);
    [n3] = dichotomous_method_derivatives(f3, -1, 3, l);
   
    %Storing data
    n1Data = [n1Data n1];
    n2Data = [n2Data n2];
    n3Data = [n3Data n3];
    lData = [lData l];
end

figure(1)
plot(lData, n1Data, 'm-o')
grid on
title('f_1(x) vs l')
xlabel('l axis')
ylabel('Number of f_1(x) evaluations')

figure(2)
plot(lData, n2Data, 'k-o')
grid on
title('f_2(x) vs l')
xlabel('l axis')
ylabel('Number of f_2(x) evaluations')

figure(3)
plot(lData, n3Data, 'b-o')
grid on
title('f_3(x) vs l')
xlabel('l axis')
ylabel('Number of f_3(x) evaluations')

%%
%Task 2
fig = 4;    %   figure index
for j = 1:1:3
    f = functions{j};   %   for loop picks function

    figure(fig)

    i = 1;  % subplot index

    for l = 0.005:0.005:0.02
        %   creates data for each l 
        [~, aData, bData, kData] = dichotomous_method_derivatives(f, -1, 3, l);
      
        % plot data
        subplot(1, 4, i)
        plot(kData, aData, 'r-o')
        hold on
        plot(kData, bData, 'g-o')
        grid on
        
        title(['l = ', num2str(l)])
        xlabel('Iterations k')
        ylabel('Interval for each k, [a_k, b_k]')
        legend('a_k', 'b_k')
        
        % figure title
        sgtitle(['Diagrams of f_', num2str(j), '(x) = ', functions_labels{j}])

        i = i + 1;  % new subplot
    end

    fig = fig + 1;  % creates new figure
end
%%
% algorithm
function[i, aMat, bMat, kMat] = dichotomous_method_derivatives(f, a, b, l)

    precision = l/(b - a);
    n = numEvaluations(precision);

    % creates symbolic f
    syms x; 
    f_sym = f(x);

    % evaluates f'(x)
    df_sym = diff(f_sym, x);

    % symbolic to function handle
    df_fun = matlabFunction(df_sym);
    
    i = 0; 
    
    aMat = [];
    bMat = [];
    kMat = [];

    for k = 1:1:n

        aMat = [aMat a];
        bMat = [bMat b];
        kMat = [kMat k];

        x_k = (a + b)/2;

        df = df_fun(x_k); % = f'(x_k)

        if df > 0
            b = x_k;    % b_{k+1}
            i = i + 1;
        elseif df < 0
            a = x_k;    % a_{k+1}
            i = i + 1;
        elseif df == 0
            break
        end

    end

end

function[q] = numEvaluations(pr)
    q = 1;
    %   checks precision 
    while   (1/2)^q > pr
        q = q + 1;
    end
    %   q = counter for f'(x) evaluations
end


