function plot_modes(tm_prob, label)
    n_modes = 5;
    t = tiledlayout(n_modes, 3);

    for k = 1:3
        if k == 1
            tm_prob = tm_prob.setPhase(0, 0);
        elseif k == 2
            tm_prob = tm_prob.setPhase(pi, 0);
        else
            tm_prob = tm_prob.setPhase(pi, pi);
        end

        tm_prob = tm_prob.assemble();
        [beta_d, mode] = tm_prob.solveEigmodes(n_modes);
        
        for n = 1:n_modes
            nexttile(3*(n-1) + k);
           
            mode0 = mode(:,n);
    
            mode0_node = tm_prob.modeToNodes(mode0);

            % get node at center
            n_center = tm_prob.closestNode(tm_prob.geo_d/2, tm_prob.geo_d/2);

            mode0_node = mode0_node .* exp(-1j*(angle(mode0_node(n_center))+pi/2));
    
            tri = delaunay(tm_prob.mesh.Nodes(1, :), tm_prob.mesh.Nodes(2, :));
            trisurf(tri, tm_prob.mesh.Nodes(1, :), tm_prob.mesh.Nodes(2, :), real(mode0_node)/max(real(mode0_node)), 'EdgeColor', 'none');
            hold on;
            shading interp;
            view(0, 90);
            cmap = customcolormap([0 .25 .5 .75 1], {'#9d0142','#f66e45','#ffffbb','#65c0ae','#5e4f9f'});
            colormap(cmap);
            clim([-1, 1]);
            xlim([0, tm_prob.geo_d]);
            ylim([0, tm_prob.geo_d]);
            xticks([]);
            yticks([]);
            
            phi = linspace(0, 2*pi, 100);
            plot3(tm_prob.geo_a*cos(phi)+tm_prob.geo_d/2, tm_prob.geo_a*sin(phi)+tm_prob.geo_d/2, 100+0*phi, "k-");

            if n == 1
                if k == 1
                    title("\Gamma");
                elseif k == 2
                    title("X");
                else
                    title("M");
                end
            end

            if k == 1
                ylabel("Mode " + int2str(n));
            end

        end
    end

    cb = colorbar;
    cb.Label.String = label;
    cb.Layout.Tile = "south";
    
end