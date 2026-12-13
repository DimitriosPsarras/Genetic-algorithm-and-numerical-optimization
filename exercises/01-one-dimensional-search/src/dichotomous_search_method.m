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
% task 1
% Arrays for storage of data
operation_count1 = [];  %operations of f1
operation_count2 = [];  %same for f2
operation_count3 = [];  %same for f3
epsilonData = [];

for epsilon = 0.001:0.0002:0.0048
    [i1] = dichotomous_search(f1, -1, 3, 0.01, epsilon);
    [i2] = dichotomous_search(f2, -1, 3, 0.01, epsilon);
    [i3] = dichotomous_search(f3, -1, 3, 0.01, epsilon);

    operation_count1 = [operation_count1 i1];
    operation_count2 = [operation_count2 i2];
    operation_count3 = [operation_count3 i3];
    epsilonData = [epsilonData epsilon];
end

% plots
figure(1)
plot(epsilonData, operation_count1, 'm-o');
grid on;
title('f_1(x) vs ε')
xlabel('ε (epsilon) axis')
ylabel('Number of f_1(x) evaluations')

figure(2)
plot(epsilonData, operation_count2, 'k-o');
grid on;
title('f_2(x) vs ε')
xlabel('ε (epsilon) axis')
ylabel('Number of f_2(x) evaluations')

figure(3)
plot(epsilonData, operation_count3, 'b-o');
grid on;
title('f_3(x) vs ε')
xlabel('ε (epsilon) axis')
ylabel('Number of f_3(x) evaluations')

%%
% task 2
operation_count4 = [];  %ops of f1
operation_count5 = [];  %ops of f2
operation_count6 = [];  %ops of f3
lData = [];

for l = 0.003:0.001:0.02
    [i4] = dichotomous_search(f1, -1, 3, l, 0.001);
    [i5] = dichotomous_search(f2, -1, 3, l, 0.001);
    [i6] = dichotomous_search(f3, -1, 3, l, 0.001);

    operation_count4 = [operation_count4 i4];
    operation_count5 = [operation_count5 i5];
    operation_count6 = [operation_count6 i6];
    lData = [lData l];
   
end

% plots
figure(4)
plot(lData, operation_count4, 'm-o');
grid on
title('f_1(x) vs l')
xlabel('l axis')
ylabel('Number of f_1(x) evaluations')

figure(5)
plot(lData, operation_count5, 'k-o');
grid on
title('f_2(x) vs l')
xlabel('l axis')
ylabel('Number of f_2(x) evaluations')

figure(6)
plot(lData, operation_count6,'b-o');
grid on
title('f_3(x) vs l')
xlabel('l axis')
ylabel('Number of f_3(x) evaluations')

%%
% task 3

fig = 7;
for j = 1:3

    f = functions{j};
    
    figure(fig) 

    i = 1;  %index for figure subplot
    
    for l = 0.005:0.005:0.02

        [~, aMat, bMat, kMat] = dichotomous_search(f, -1, 3, l, 0.001);
    
        %subplot for l value
        subplot(1, 4, i);
    
        plot(kMat, aMat, 'r-o');
        hold on
        plot(kMat, bMat, 'g-o');
        grid on
    
        %title
        title(['l = ',num2str(l)])
        xlabel('k iterations')
        ylabel('Interval for each k, [a_k, b_k]')
        legend('a_k', 'b_k')
        
        %figure title 
        sgtitle(['Diagrams of f_', num2str(j), '(x) = ', functions_labels{j}])
    
        %change subplot
        i = i + 1;
    end

    %change figure
    fig = fig + 1;
end 
         
%%
% dichotomy function algorithm

function[i, aData, bData, kData] = dichotomous_search(f, a, b, l, epsilon)

    aData = [];
    bData = [];
    kData = [];
    
    k = 1; %index for iterations initialize
    i = 0;  %index for f(x) evaluations

    while(b - a >= l)
        % store new subsection
        aData = [aData a];
        bData = [bData b];
        kData = [kData k];
        % search for new subsection
        x1 = (a + b)/2 - epsilon;
        x2 = (a + b)/2 + epsilon;

        % conditions for subsections
        % f(x1) < f(x2)
        if(f(x1) < f(x2))
            b = x2;
        % f(x1) >= f(x2)
        else
            a = x1;
        end
        k = k + 1;
        i = i + 2;
    end

end



