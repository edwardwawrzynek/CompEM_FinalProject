clc; clear; close all;

c0 = 3*1e8; % speed of light
eps_r = 9; % dielectric permittivity
geo_a = 2.5e-3;
geo_d = 1e-2;
beta = @(rad) (1 + (eps_r-1)*(rad < geo_a)); % beta
%beta = 1;
alpha = 1; % alpha

% setup problem and mesh
prob = PeriodicFEMProblem(alpha, beta);
prob = prob.rodMesh(geo_a, geo_d);

% identify periodic elements
prob = prob.constructDOFs();

figure;
% set periodicity
theta2 = 0;
for theta1 = -pi:0.1:pi
    prob = prob.setPhase(theta1, theta2);
    
    disp("setup");
    % assemble matrix and solve
    prob = prob.assemble();
    beta = prob.solveEig(3);
    plot(theta1, beta(1) * geo_d, 'r.');
    plot(theta1, beta(2) * geo_d, 'b.');
    plot(theta1, beta(3) * geo_d, 'k.');
    hold on;
end

xlabel("k_xd");
ylabel("\beta d");
