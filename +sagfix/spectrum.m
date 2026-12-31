function [F,e]=spectrum(L,c)
% Full spectrum including the nullspace, exactly c orthonormal columns.
assert(issymmetric(L)&&c>=1&&c<size(L,1));
[U,D]=eig(full(L)); [e,ind]=sort(diag(D),'ascend');
F=U(:,ind(1:c));
assert(norm(F'*F-eye(c),'fro')<1e-8);
end
