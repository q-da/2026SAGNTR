function obj=objapggntrr(X,cores,L,lambda)   
N=size(cores,1);
Y = cores_2_tensor(cores);
XMY=X-Y;
XMY=tensor(XMY);
FXMY=ttt(XMY,XMY,1:N);
GN2=classical_mode_unfolding(cores{N,1}, 2);
 WLW=GN2'*L*GN2;
 TWLW=trace(WLW);
 obj=1/2*FXMY+1/2*lambda*TWLW;
% obj=1/2*obj;
%obj=1/2*FXMY;
end