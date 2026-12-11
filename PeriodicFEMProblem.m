classdef PeriodicFEMProblem
    properties
        alpha % pde parameter
        beta % pde parameter

        mesh % mesh data
        geo_a % rod radius
        geo_d % unit cell size

        doDirichlet % if there is a dirichlet condition on the rod surface
        doNeumann % if there is a neumann condition on the rod surface

        theta1 % phase change across boundary 1
        theta2 % phase change across boundary 2

        numDOF,
        nodeDOF
        secondary1Map
        secondary2Map

        Kalpha % left system matrix
        Kbeta % right system matrix
    end

    methods
        function obj = PeriodicFEMProblem(alpha, beta)
            obj.doDirichlet = false;

            obj.alpha = alpha;
            obj.beta = beta;
        end

        function obj = setPhase(obj, theta1, theta2)
            obj.theta1 = theta1;
            obj.theta2 = theta2;
        end

        % import the rod mesh from gmsh
        function obj = rodMesh(obj, a, d)
            % import the rod mesh from gmsh
            rod;

            obj.geo_a = a;
            obj.geo_d = d;

            obj.mesh.Nodes = msh.POS(:, 1:2).';
            obj.mesh.Elements = msh.TRIANGLES(:, 1:3).';
        end

        % import the rod mesh from gmsh
        function obj = rodVeinMesh(obj, a, d)
            % import the rod mesh from gmsh
            rod_vein;

            obj.geo_a = a;
            obj.geo_d = d;

            obj.mesh.Nodes = msh.POS(:, 1:2).';
            obj.mesh.Elements = msh.TRIANGLES(:, 1:3).';
        end

        % import the rod mesh from gmsh
        function obj = pecRodMesh(obj, a, d)
            % import the rod mesh from gmsh
            pec_rod;

            obj.geo_a = a;
            obj.geo_d = d;

            obj.mesh.Nodes = msh.POS(:, 1:2).';
            obj.mesh.Elements = msh.TRIANGLES(:, 1:3).';
        end

        % import the bragg stack mesh from gmsh
        function obj = braggMesh(obj, a, d, n)
            if nargin < 4
                n = 0;
            end
            % import the rod mesh from gmsh
            if n == 0
                bragg_stack_0;
            elseif n == 1
                bragg_stack_1;
            elseif n == 2
                bragg_stack_2;
            elseif n == 3
                bragg_stack_3;
            elseif n == 4
                bragg_stack_4;
            elseif n == 5
                bragg_stack_5;
            end

            obj.geo_a = a;
            obj.geo_d = d;

            obj.mesh.Nodes = msh.POS(:, 1:2).';
            obj.mesh.Elements = msh.TRIANGLES(:, 1:3).';
        end

        % plot the mesh
        % if doLabels is true the elements and nodes are labeled by index
        function plotMesh(obj, doLabels)
            if nargin < 2
                doLabels = true;
            end
            % nodes
            pos = obj.mesh.Nodes;
            % connectivity matrix
            n = obj.mesh.Elements;
            % number of nodes and triangles
            Nnod = length(pos);
            Ntri = length(n);

            figure();
            hold on;
            for i=1:Ntri
                elem = n(:,i);
                tri_x = [pos(1,elem(1)) pos(1,elem(2)) pos(1,elem(3)) pos(1,elem(1))];
                tri_y = [pos(2,elem(1)) pos(2,elem(2)) pos(2,elem(3)) pos(2,elem(1))];
                plot(tri_x, tri_y, 'k-');
            end
            if doLabels
                for i=1:Nnod
                    text(pos(1,i), pos(2,i), num2str(i), "HorizontalAlignment", "center", "VerticalAlignment","middle", "BackgroundColor", [0.8,0.8,0.8,1]);
                end
                for i=1:Ntri
                    text(mean(pos(1,n(:,i))), mean(pos(2,n(:,i))), num2str(i), "HorizontalAlignment", "center", "VerticalAlignment","middle", "BackgroundColor", [1,1,1,0.8]);
                end
            end
        end

        % compute (a_l, b_l, c_l) for the l=1,2,3 basis functions defined
        % on element e
        % the result is index (l, coef), where a is coef=1, b is coef=2, c
        % is coef=3
        function abc = elemABC(obj, e)
            % get node positions
            elems = obj.mesh.Elements;
            n = obj.mesh.Nodes;
            x = n(1,elems(:,e));
            y = n(2,elems(:,e));

            abc = [(x(2)*y(3)-x(3)*y(2)) (y(2)-y(3)) (x(3)-x(2));
                (x(3)*y(1)-x(1)*y(3)) (y(3)-y(1)) (x(1)-x(3));
                (x(1)*y(2)-x(2)*y(1)) (y(1)-y(2)) (x(2) - x(1))];
        end

        % compute the area of element e
        function delta_e = areaElem(obj, e)
            abc = obj.elemABC(e);
            delta_e = 0.5*(abc(1,2)*abc(2,3) - abc(2,2)*abc(1,3));
        end

        % check if the given node index di is a dirichlet node
        function d=isDirichlet(obj, di)
            d = false;

            if ~obj.doDirichlet
                return;
            end
            
            if abs((obj.mesh.Nodes(1, di)-obj.geo_d/2)^2 + (obj.mesh.Nodes(2, di)-obj.geo_d/2)^2 - obj.geo_a^2) < 1e-4
                d = true;
            end
        end
        
        % find the node closest to the given position
        function n=closestNode(obj, x, y)
            n = 0;
            dist = 1e10;
            for ni=1:size(obj.mesh.Nodes, 2)
                d = (x - obj.mesh.Nodes(1, ni))^2 + (y - obj.mesh.Nodes(2,ni))^2;
                if d < dist
                    dist = d;
                    n = ni;
                end
            end
        end

        % check if the given node index di is a secondary1 boundary
        % return false is not, index of primary node if so
        function s1=isSecondary1(obj, di)
            s1=false;
            node = obj.mesh.Nodes(:, di);
            if abs(node(1) - obj.geo_d) < 1e-10 && (abs(node(2)) > 1e-10)
                % identify cooresponding part of mesh
                s1 = obj.closestNode(node(1) - obj.geo_d, node(2));
            end
        end

        % check if the given node index di is a secondary2 boundary
        % return false is not, index of primary node if so
        function s2=isSecondary2(obj, di)
            s2=false;
            node = obj.mesh.Nodes(:, di);
            if abs(node(2) - obj.geo_d) < 1e-10 && (abs(node(1)) > 1e-10)
                % identify cooresponding part of mesh
                s2 = obj.closestNode(node(1), node(2) - obj.geo_d);
            end
        end
        
        % identify nodes which have unknowns associated and those that do not
        % set obj.nodeDOF to the unkown index or 0 if the node doesn't have
        % an associated unkown
        % set obj.numDOF to the number of unkowns
        % set obj.secondary1Map to map the secondary nodes to primary
        % node
        % set obj.secondary2Map to map the secondary nodes to primary
        % node
        function obj = constructDOFs(obj)
            obj.numDOF = 0;
            obj.nodeDOF = zeros(size(obj.mesh.Nodes, 2),1);
            obj.secondary1Map = zeros(size(obj.mesh.Nodes, 2),1);
            obj.secondary2Map = zeros(size(obj.mesh.Nodes, 2),1);


            for di=1:size(obj.mesh.Nodes, 2)
                if ~obj.isDirichlet(di)
                    s1 = obj.isSecondary1(di);
                    s2 = obj.isSecondary2(di);
                    if s1
                        obj.secondary1Map(di) = s1;
                    elseif s2
                        obj.secondary2Map(di) = s2;
                    else
                        obj.numDOF = obj.numDOF + 1;
                        obj.nodeDOF(di) = obj.numDOF;
                    end
                end
            end
        end

        function [dof_index, coef] = mapNodeToUnkown(obj, n, allow_periodic)
            dof_index = obj.nodeDOF(n);
            coef = 1;

            if nargin < 3
                allow_periodic=true;
            end

            if dof_index == 0 && allow_periodic
                % check if this is a periodic secondary node
                s1 = obj.secondary1Map(n);
                s2 = obj.secondary2Map(n);

                if s1 ~= 0
                    coef = exp(1j*obj.theta1);
                    % get unkown index for primary node
                    dof_index = obj.mapNodeToUnkown(s1, false);
                    assert(dof_index ~= 0);
                elseif s2 ~= 0
                    coef = exp(1j*obj.theta2);
                    dof_index = obj.mapNodeToUnkown(s2, false);
                    assert(dof_index ~= 0);
                end
            end
        end

        function alpha_e = alphaElem(obj, e)
            % ALPHA_E assign alpha values in the scenario of variable or 
            % constant obj.alpha.
            % alpha_e = obj.alphaElem(e)
            %
            % INPUTS
            % e          the element for which obj.alpha is to be
            %            evaluated
            %
            % OUTPUTS
            % alpha_e    if obj.alpha is a function handle this is the function 
            %            evaluated at the centroid of the element cell. If it is
            %            a constant it is set equal to that value.

            if isa(obj.alpha, 'function_handle') 

                elems = obj.mesh.Elements; % elements
                n = obj.mesh.Nodes; % nodes

                alpha_e = zeros(1,size(e,2)); % initialize
                for k = 1:numel(e)
                    node_indices = elems(:,e(k)); % indices for the element

                    % fine the centroid
                    centroidX = (n(1, node_indices(1)) + n(1, node_indices(2)) ...
                        + n(1, node_indices(3))) / 3;
                    centroidY = (n(2, node_indices(1)) + n(2, node_indices(2)) ...
                        + n(2, node_indices(3))) / 3;

                    % evaluate alpha
                    if nargin(obj.alpha) == 2 % cartesian alpha
                        alpha_e(k) = obj.alpha(centroidX, centroidY);
                    else
                        % radial alpha
                        centroid_rho = sqrt((centroidX-obj.geo_d/2)^2 + (centroidY-obj.geo_d/2)^2);
                        alpha_e(k) = obj.alpha(centroid_rho);
                    end
                end
            else
                alpha_e = obj.alpha * ones(1,size(e,2)); % constant
            end
        end

        function beta_e = betaElem(obj, e)
            % BETA_E assign beta values in the scenario of variable or 
            % constant obj.beta.
            % beta_e = obj.betaElem(e)
            %
            % INPUTS
            % e          the element for which obj.beta is to be
            %            evaluated
            %
            % OUTPUTS
            % beta_e     if obj.beta is a function handle this is the function 
            %            evaluated at the centroid of the element cell. If it is
            %            a constant it is set equal to that value.

            if isa(obj.beta, 'function_handle') 

                elems = obj.mesh.Elements; % elements
                n = obj.mesh.Nodes; % nodes

                beta_e = zeros(1,size(e,2)); % initialize
                for k = 1:numel(e)
                    node_indices = elems(:,e(k)); % indices for the element

                    % find the centroid
                    centroidX = (n(1, node_indices(1)) + n(1, node_indices(2)) ...
                        + n(1, node_indices(3))) / 3;
                    centroidY = (n(2, node_indices(1)) + n(2, node_indices(2)) ...
                        + n(2, node_indices(3))) / 3;

                    % evaluate beta
                    if nargin(obj.beta) == 2 % cartesian beta
                        beta_e(k) = obj.beta(centroidX, centroidY);
                    else
                        % radial beta
                        centroid_rho = sqrt((centroidX-obj.geo_d/2)^2 + (centroidY-obj.geo_d/2)^2);
                        beta_e(k) = obj.beta(centroid_rho);
                    end
                end
            else
                beta_e = obj.beta * ones(1,size(e,2)); % constant
            end
        end

        function obj = assembleKalpha(obj)
            % ASSEMBLEKALPHA assemble Kalpha
            % obj = obj.assembleKalpha()
            %
            % INPUTS
            %
            % OUTPUTS
            % obj        FEMproblem pobject with obj.Kalpha additively updated with
            %            the K_alpha term

            elems = obj.mesh.Elements;
            for e=1:size(elems,2)
                % get nodes of element
                node_indices = elems(:,e);
                delta_e = obj.areaElem(e);
                abc = obj.elemABC(e);
                alpha_e = obj.alphaElem(e);

                for l = 1:length(node_indices)
                    for k = 1:length(node_indices)
                        % get corresponding node indices
                        i = node_indices(l); j = node_indices(k);
                        % convert to system matrix index
                        [in, l_coef] = obj.mapNodeToUnkown(i);
                        [jn, k_coef] = obj.mapNodeToUnkown(j);
                        if in == 0 || jn == 0
                            continue;
                        end

                        % inner product of grad of l-th and k-th elements on e
                        obj.Kalpha(in,jn) = obj.Kalpha(in,jn) ...
                            + alpha_e * (1/(4*delta_e) * (abc(l,2)*abc(k,2) + abc(l,3)*abc(k,3))) * l_coef * conj(k_coef);
                    end
                end
            end
        end

        function obj = assembleKbeta(obj)
            % ASSEMBLEKBETA Add K_beta to the Kbeta matrix.
            % obj = obj.assembleKbeta()
            %
            % INPUTS
            %
            % OUTPUTS
            % obj        FEMproblem pobject with obj.Kbeta additively updated with
            %            the K_beta term

            elems = obj.mesh.Elements;
            for e=1:size(elems,2) % for each element

                % get nodes of element
                node_indices = elems(:,e);
                delta_e = obj.areaElem(e);
                beta_e = obj.betaElem(e);

                %assert(beta_e == 1);

                for l = 1:length(node_indices)
                    for k = 1:length(node_indices)
                        % get corresponding node indices
                        i = node_indices(l); j = node_indices(k);
                        % convert to system matrix index
                        [in, l_coef] = obj.mapNodeToUnkown(i);
                        [jn, k_coef] = obj.mapNodeToUnkown(j);
                        if in == 0 || jn == 0
                            continue;
                        end

                        delta_ij = 1;
                        if l == k
                            delta_ij = 2;
                        end

                        % product of l-th and k-th elements on e
                        obj.Kbeta(in,jn) = obj.Kbeta(in,jn) ...
                            + beta_e * delta_e/12 * delta_ij * l_coef * conj(k_coef);
                    end
                end
            end
        end

        function obj = assemble(obj)
            obj.Kalpha = zeros(obj.numDOF);
            obj.Kbeta = zeros(obj.numDOF);

            obj = obj.assembleKalpha();
            obj = obj.assembleKbeta();
        end
        
        % solve for the smallest n eigenvalues of the problem
        % returns the eignevalue \beta (wavenumber in free space)
        function lambda = solveEig(obj, n)
            [D, lambda, flag] = eigs(obj.Kalpha, obj.Kbeta, n, 'smallestabs');
            lambda = sqrt(lambda);
            lambda = diag(lambda);
        end

        % solve for the smallest n eigenvalues and eigenvectors of the problem
        % returns the eignevalue \beta (wavenumber in free space)
        function [lambda, D] = solveEigmodes(obj, n)
            [D, lambda, flag] = eigs(obj.Kalpha, obj.Kbeta, n, 'smallestabs');
            lambda = sqrt(lambda);
            lambda = diag(lambda);
        end

        % convert an eigenmode of unknowns to eigenmode on all nodes
        function node_phi = modeToNodes(obj, phi)
            node_phi = zeros(1, size(obj.mesh.Nodes, 2));

            for n=1:size(obj.mesh.Nodes, 2)
                [ui, coef] = obj.mapNodeToUnkown(n, true);
                % if not dirichlet, populate value
                if ui ~= 0
                    node_phi(n) = phi(ui) * coef;
                end
            end
        end
    end
end