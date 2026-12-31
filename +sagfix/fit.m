function [H,G,trace] = fit(X,G,P,W,lambda)
% Three cyclic block updates. P maps free rows to images in label-first order.
n = size(X,3);
c = size(G{1},1)*size(G{2},3);
L = diag(sum(W,2))-W;
D = P'*P;
Q = P'*L*P;
dNorm = norm(D,2);
qNorm = norm(Q,2);
D = sparse(D); Q = sparse(Q); P = sparse(P);
rand(size(X,1)*size(X,2),c); % Preserve the original basis initialization draw.
A = abs(randn(size(P,2),c));
Aprev = A;
for j=1:3
    Xmode{j} = reshape(permute(X,circshift(1:3,1-j)),size(X,j),[]);
    Z{j} = reshape(permute(G{j},[2 1 3]),size(G{j},2),[]);
end
previous = Z;
t0 = 0; t1 = 1;
trace = zeros(100,1);
for sweep=1:100
    beta = (t0-1)/t1;
    for j=1:2
        M = chain(G,j);
        gram = M'*M;
        Y = Z{j}+beta*(Z{j}-previous{j});
        previous{j} = Z{j};
        step = 1/max(norm(gram,2),realmin);
        Z{j} = max(0,Y-step*(Y*gram-Xmode{j}*M));
        G{j} = fold(Z{j},size(G{j}));
    end
    U = chain(G,3);
    Y = A+beta*(A-Aprev);
    Aprev = A;
    bound = dNorm*norm(U'*U,2)+lambda*qNorm;
    A = sagfix.project(Y,D,Q,U,P,Xmode{3},lambda,bound);
    H = P*A;
    G{3} = fold(H,size(G{3}));
    trace(sweep) = (norm(Xmode{3}-H*U','fro')^2 + lambda*sum(sum(H.*(L*H))))/2;
    assert(isfinite(trace(sweep)),'Nonfinite objective.');
    if sweep>1 && abs(trace(sweep)-trace(sweep-1)) < 1e-5*trace(sweep), break; end
    t0 = t1;
    t1 = (1+sqrt(4*t0^2+1))/2;
end
trace = trace(1:sweep);
end

function M = chain(G,j)
% Contract the two remaining cores in cyclic order.
left = G{mod(j,3)+1};
right = G{mod(j+1,3)+1};
[a,h,b] = size(left);
[~,w,d] = size(right);
C = reshape(left,a*h,b)*reshape(right,b,w*d);
M = reshape(permute(reshape(C,a,h,w,d),[2 3 4 1]),h*w,d*a);
end

function core = fold(Z,shape)
core = permute(reshape(Z,shape([2 1 3])),[2 1 3]);
end
