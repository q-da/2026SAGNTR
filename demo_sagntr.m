function demo_sagntr
% A synthetic example that needs neither benchmark images nor toolboxes.
state = rng;
restore = onCleanup(@()rng(state));
rng(42,'twister');
n = 32;
X = 0.02*rand(8,8,n);
y = zeros(n,1);
for j=1:4
    ids = j:4:n;
    X(2*j-1:2*j,:,ids) = X(2*j-1:2*j,:,ids)+1;
    y(ids(1:2)) = j;
end
[H,model] = sagntr(X,y,[2 3 2],6,1,true,11);
assert(all(isfinite(H(:))) && min(H(:))>=0);
assert(isequal(H(1:4,:),H(5:8,:)));
assert(isequal(H,reshape(permute(model.cores{3},[2 1 3]),n,[])));
assert(model.initialGraph.ok && model.objective(end)<model.objective(1));
fprintf('Passed: %d images, %d sweeps, objective %.5g -> %.5g\n',...
    n,numel(model.objective),model.objective(1),model.objective(end));
end
