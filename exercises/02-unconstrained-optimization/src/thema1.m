% symbolic function
syms x y;
f =  (1/3)*x^2 + 3*y^2;

fh = matlabFunction(f, 'Vars', {[x, y]});
% std_k είναι σημεία που επιστρέφουν οι αλγόριθμοι και τα παίρνει απο το
% workspace , αλλάζουν χειροκείνητα
% starting_points = {[-1, -1], [0, 0], [1, 1], [std1(1), std1(2)]};
starting_points = {[-1, -1], [0, 0], [1, 1]};

% plot function


figure;
fsurf(f, [-20 20 -20 20])
shading interp
colormap parula
colorbar
zlim = ([-1, 1]);
grid on

hold on
for i = 1:1:length(starting_points)
    [point] = starting_points{i};
    z1 = fh(point) ;
    plot3(point(1), point(2), z1, 'r-o', 'Markersize', 10, 'MarkerFaceColor', 'r')
    zlim = ([-1, 1]);
end


% contour function 
% τρέχει με δεδομένα workspace και παίρνει δεδομένα για το διάγραμμα από
% συναρτήσεις που έχουν ήδη τρέξει και τον πίνακα Α

%[X, Y] = meshgrid(linspace(-3, 3, 100), linspace(-3, 3, 100));

%XY = [X(:), Y(:)];     

%Z = fh(XY);            
%Z = reshape(Z, size(X));

%figure;
%contourf(X, Y, Z, 10, 'LineColor', 'none')  % 30 επίπεδα
%colormap parula
%colorbar
%hold on

%grid on
%title('Contour plot της f(x,y)')
%xlabel('x')
%ylabel('y')

%hold on
%plot(A(1,:), A(2,:), 'r-o', ...
%     'LineWidth', 2, 'MarkerFaceColor', 'r'); % A πινακάς που προκύπτει απτο workspace






