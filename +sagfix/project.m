function [Z,grad]=project(Y,PP,Q,U,P,X,lambda,Lz)
% Q=P'*L*P. Evaluate both terms at the extrapolated point.
grad=PP*Y*(U'*U)-P'*(X*U)+lambda*(Q*Y);
assert(isfinite(Lz)&&Lz>=0);
if Lz==0
 assert(~any(grad(:))); Z=max(0,Y);
else
 Z=max(0,Y-grad/Lz);
end
assert(all(isfinite(Z(:))) && all(Z(:)>=0));
end
