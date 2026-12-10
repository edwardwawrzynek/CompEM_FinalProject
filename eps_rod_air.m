clc; clear; close all;

c0 = 3*1e8; % speed of light
eps_r = 9; % dielectric permittivity
geo_a = 2.3e-2;
geo_d = 5e-2;

% TM problem
beta = @(rad) (1 + (eps_r-1)*(rad > geo_a));
alpha = 1;
% setup problem and mesh
tm_prob = PeriodicFEMProblem(alpha, beta);
tm_prob = tm_prob.rodVeinMesh(geo_a, geo_d);
tm_prob = tm_prob.constructDOFs();

% TE problem
beta = 1; % beta
alpha = @(rad) 1./(1 + (eps_r-1)*(rad > geo_a)); % alpha
te_prob = PeriodicFEMProblem(alpha, beta);
te_prob = te_prob.rodVeinMesh(geo_a, geo_d);
te_prob = te_prob.constructDOFs();

%% plot eigenmodes
fig = figure;
fig.Units = 'inches';
fig.Position = [1, 1, 5.5, 4.5]; % [left, bottom, width, height]
plot_modes(tm_prob, "Re(E_z)");

exportgraphics(gcf, "tm_modes_air.png", Resolution=500);
exportgraphics(gcf, "tm_modes_air.pdf");

fig = figure;
fig.Units = 'inches';
fig.Position = [1, 1, 5.5, 4.5]; % [left, bottom, width, height]
plot_modes(te_prob, "Re(H_z)");

exportgraphics(gcf, "te_modes_air.png", Resolution=500);
exportgraphics(gcf, "te_modes_air.pdf");

%%
% plot dispersion at symmetry points
fig = figure;
fig.Units = 'inches';
fig.Position = [1, 1, 2.3866, 3]; % [left, bottom, width, height]
t = tiledlayout(1, 1, 'Padding', 'tight', 'TileSpacing', 'tight');
nexttile;

plot_sym_points(tm_prob, 3, "black", "TM");
plot_sym_points(te_prob, 3, "red", "TE");

exportgraphics(gcf, "rod_sym_air.png", Resolution=500);
exportgraphics(gcf, "rod_sym_air.pdf");

%%
% plot full dispersion surface
fig = figure;
fig.Units = 'inches';
fig.Position = [1, 1, 3.2, 3]; % [left, bottom, width, height]
t = tiledlayout(1, 1, 'Padding', 'tight', 'TileSpacing', 'tight');
nexttile;

plot_dispersion_surface(tm_prob, 2);
view(-45, 8.6);

exportgraphics(gcf, "rod_tm_air.png", Resolution=500);
exportgraphics(gcf, "rod_tm_air.pdf");
%%
% plot full dispersion surface
fig = figure;
fig.Units = 'inches';
fig.Position = [1, 1, 3.2, 3]; % [left, bottom, width, height]
t = tiledlayout(1, 1, 'Padding', 'tight', 'TileSpacing', 'tight');

plot_dispersion_surface(te_prob, 2);
view(-45, 8.6);

exportgraphics(gcf, "rod_te_air.png", Resolution=500);
exportgraphics(gcf, "rod_te_air.pdf");

