clc; clear; close all;

c0 = 3*1e8; % speed of light
eps_r = 9; % dielectric permittivity
geo_a = 1.5e-2;
geo_d = 5e-2;

% TM problem
beta = @(rad) (1 + (eps_r-1)*(rad > geo_a));
alpha = 1;
% setup problem and mesh
tm_prob = PeriodicFEMProblem(alpha, beta);
tm_prob = tm_prob.rodMesh(geo_a, geo_d);
tm_prob = tm_prob.constructDOFs();

% TE problem
beta = 1; % beta
alpha = @(rad) 1./(1 + (eps_r-1)*(rad > geo_a)); % alpha
te_prob = PeriodicFEMProblem(alpha, beta);
te_prob = te_prob.rodMesh(geo_a, geo_d);
te_prob = te_prob.constructDOFs();

%%
% plot dispersion at symmetry points
figure;
plot_sym_points(tm_prob, 3, "black", "TM");
plot_sym_points(te_prob, 3, "red", "TE");

%%
% plot full dispersion surface
figure;
plot_dispersion_surface(tm_prob, 2);

%%
% plot full dispersion surface
figure;
plot_dispersion_surface(te_prob, 2);

