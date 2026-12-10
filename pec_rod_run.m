clc; clear; close all;

c0 = 3*1e8; % speed of light
geo_a = 1.5e-2;
geo_d = 5e-2;

% TM problem
beta = 1;
alpha = 1;
% setup problem and mesh
tm_prob = PeriodicFEMProblem(alpha, beta);
tm_prob = tm_prob.pecRodMesh(geo_a, geo_d);
tm_prob.doDirichlet = true;
tm_prob = tm_prob.constructDOFs();

% TE problem
beta = 1; % beta
alpha = 1; % alpha
te_prob = PeriodicFEMProblem(alpha, beta);
te_prob = te_prob.pecRodMesh(geo_a, geo_d);
te_prob = te_prob.constructDOFs();

%% plot eigenmodes
fig = figure;
fig.Units = 'inches';
fig.Position = [1, 1, 5.5, 4.5]; % [left, bottom, width, height]
plot_modes(tm_prob, "Re(E_z)");

exportgraphics(gcf, "pec_tm_modes.png", Resolution=500);
exportgraphics(gcf, "pec_tm_modes.pdf");

fig = figure;
fig.Units = 'inches';
fig.Position = [1, 1, 5.5, 4.5]; % [left, bottom, width, height]
plot_modes(te_prob, "Re(H_z)");

exportgraphics(gcf, "pec_te_modes.png", Resolution=500);
exportgraphics(gcf, "pec_te_modes.pdf");

%%
% plot dispersion at symmetry points
fig = figure;
fig.Units = 'inches';
fig.Position = [1, 1, 2.3866, 3]; % [left, bottom, width, height]
t = tiledlayout(1, 1, 'Padding', 'tight', 'TileSpacing', 'tight');
nexttile;

plot_sym_points(tm_prob, 3, "black", "TM");
plot_sym_points(te_prob, 3, "red", "TE");

ylim([0 3]);

exportgraphics(gcf, "pec_rod_sym.png", Resolution=500);
exportgraphics(gcf, "pec_rod_sym.pdf");

%%
% plot full dispersion surface
fig = figure;
fig.Units = 'inches';
fig.Position = [1, 1, 3.2, 3]; % [left, bottom, width, height]
t = tiledlayout(1, 1, 'Padding', 'tight', 'TileSpacing', 'tight');
nexttile;

plot_dispersion_surface(tm_prob, 2);
clim([0 3]);
zlim([0 3]);
view(-45, 8.6);

exportgraphics(gcf, "pec_rod_tm.png", Resolution=500);
exportgraphics(gcf, "pec_rod_tm.pdf");
%%
% plot full dispersion surface
fig = figure;
fig.Units = 'inches';
fig.Position = [1, 1, 3.2, 3]; % [left, bottom, width, height]
t = tiledlayout(1, 1, 'Padding', 'tight', 'TileSpacing', 'tight');

plot_dispersion_surface(te_prob, 2);
clim([0 3]);
zlim([0 3]);
view(-45, 8.6);

exportgraphics(gcf, "pec_rod_te.png", Resolution=500);
exportgraphics(gcf, "pec_rod_te.pdf");

