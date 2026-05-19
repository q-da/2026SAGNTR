clear;
clc;
rng('default')
load('COIL20.mat')
fea=NormalizeFea(fea);
%该方法不选取类数，将全部的数据用于聚类
nk=20;
%r1*r3=nk;
r1=5;
r2=12;
r3=4;
%
X=fea';
X=X+0*rand(size(X));
C=20;
n=1440;
l=60;

KK=[2 3 4 5 6 7 8];
lambda=[0 1 100 500 1000 5000 10000];
% re=zeros(12,6,length(INTER));

rng('default')

k1=2;
l1=4;
tic
opt=[];
opt.k=C;
opt.alpha0=0;
opt.alpha1=1;
opt.eps=1e-5;
opt.Maxiter=200;
opt.lambda=lambda(l1);
opt.alpha0=0;
opt.alpha1=1;
K=KK(k1);%用于构造相似矩阵

it=10;
rng('default')

result=zeros(it+1,6);
for j4=1:it
    %构造图初始化
    m=1440;
    [Xiter,gnditer]=randpermData(X,gnd,C,m,l);
    [n3,n1n2]=size(fea);
    TY=reshape(Xiter,[sqrt(n1n2),sqrt(n1n2),n3]);
    % TY=tensor(TY);
    n=size(TY);
    A0=rand(r1,n(1),r2);
    B0=rand(r2,n(2),r3);
    C0=rand(r3,n(3),r1);
    core0={A0;B0;C0};
    P_old=zeros(l,C);
    for ss=1:C
        for cc=1:l
            if gnditer(cc,1)==ss
                P_old(cc,ss)=1;
            end
        end
    end
    I_S=eye(m-l);
    P=zeros(m,m-l+C);
    P(1:l,1:C)=P_old;
    P(l+1:end,C+1:end)=I_S;
    %K=3;%用于构造相似矩阵
    %[~, W, ~] = CAN(Xiter, C, K);
    %[~, W, ~] = CAN2(Xiter, C, K);
    [~, W, ~] = CAN3(Xiter, C, K);
    W=refineW(W,l,C);%W_{ab}
    A=diag(sum(W,2));%D_{ab}

    %[U,V,core1,ob,iter]=apggntr(X,TY,core0,opt,A,W,l,P);
    [U,V,core1,err,iter]=apgabntr(X,TY,core0,opt,A,W,l,P);
    H=V;
    Hnew=H(l+1:end,:);
    nClass=C;
    gndnew=gnditer(l+1:end);
    %
    for i=1:10
        labelgnmf = kmeans(Hnew,nClass);
        result = ClusteringMeasure(gndnew,labelgnmf);
        MIGNMF(i)=result(2);
            ACGNMF(i)=result(1);
            PUR(i)=result(3);
    end
    r=[];
    r.mi=mean(mean(MIGNMF));
    r.acc=mean(mean(ACGNMF));
    r.pur=mean(mean(PUR));
    r.st_mi=std2(MIGNMF);
    r.st_acc=std2(ACGNMF);
    r.st_pur=std2(PUR);
    rr=[r.acc,r.st_acc,r.mi,r.st_mi,r.pur,r.st_pur];
    result1(j4,:)=rr
    disp(['the ', num2str(j4), ' obj is ', num2str(r.acc) , num2str(r.st_acc)]);

end
result(it+1,:)=mean(result(1:it,:))
t=toc
% re(1:11,1:6,l1+7*(k1-1))=result;
% re(12,6,l1+7*(k1-1))=t;
re=result;


Y = tsne(V);                  % 得到的矩阵为Nx2，N为N个样本，Y矩阵为320x2
gscatter(Y(:,1), Y(:,2),gnditer);% 若无label输入，则画出的图没有色彩区分
save('COIL20orignal.mat',"re","V")

