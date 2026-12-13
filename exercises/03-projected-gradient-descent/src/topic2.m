syms x y;
f = (1/3)*x^2 + 3*y^2;
str_f = '(1/3)*x^2 + 3*y^2';

x_start = [5; -5];
[point, k, kData, fData, xkData] = steepest_descent_projection(f, 0.01, 5, 0.5, x_start);

figure(1)
plot(kData, fData, 'r-o', 'MarkerFaceColor', 'r')
grid on
title('Σύγκλιση για s_k = 5 και γ_k = 0,5 της f(x) =',str_f)
ylabel('Τιμές αντικειμενικής συνάρτησης f(x)')
xlabel('Επαναλήψεις')

% ισοβαρείς καμπύλες αλγόριθμος
x_first = xkData(:, 1);
disp(x_first)
x_star = xkData(:, end);
x_range = linspace(-8, 8, 100);
y_range = linspace(-8, 8, 100);
[X, Y] = meshgrid(x_range, y_range);

f_anonymous = matlabFunction(f, 'Vars', {[x; y]});

Z = NaN(100, 100);
for i = 1:1:100
    for j = 1:1:100
        point = [X(i, j); Y(i, j)];
        Z(i, j) = f_anonymous(point);
    end
end

figure(2)
contourf(X, Y, Z, 30)
grid on
colormap parula
colorbar

hold on
plot(xkData(1, :), xkData(2, :), 'r-o')

title('Σύγκλιση με ισοβαρείς καμπύλες')






