function s = run_one(mws, prm)
% Kare yarık: prm.p, prm.a, prm.w (mm) -> s.f (GHz), s.S11, s.S21, s.sure (s)

% 1) Kısıtlar: geçersiz geometri CST'ye gitmesin
assert(prm.a < prm.p,   'Kisit: a < p olmali');
assert(prm.w >= 0.1,    'Kisit: w >= 0.1 mm olmali');
assert(2*prm.w < prm.a, 'Kisit: 2w < a olmali');

% 2) Eski sonucu sil, parametreleri yaz, geometriyi kur
invoke(mws, 'DeleteResults');
adlar = {'p', 'a', 'w'};
for i = 1:numel(adlar)
    invoke(mws, 'StoreDoubleParameter', adlar{i}, prm.(adlar{i}));
end
invoke(mws, 'Rebuild');

% 3) Geometri gerçekten güncellendi mi?
t = invoke(mws, 'RestoreDoubleParameter', 't');
beklenen = (prm.p^2 - 4*prm.w*(prm.a - prm.w)) * t;
hacim = invoke(invoke(mws, 'Solid'), 'GetVolume', 'FSS:cu_top');
assert(abs(hacim - beklenen) < 1e-3*beklenen, 'Geometri guncellenmedi!');

% 4) Simülasyon
tic
durum = invoke(invoke(mws, 'FDSolver'), 'Start');
s.sure = toc;
assert(double(durum) == 1, 'Cozucu basarisiz, donus degeri: %s', num2str(durum));

% 5) Sonuçları oku
agac = invoke(mws, 'Resulttree');
kok  = '1D Results\S-Parameters\';
r11 = invoke(agac, 'GetResultFromTreeItem', [kok 'SZmax(1),Zmax(1)'], '3D:RunID:0');
r21 = invoke(agac, 'GetResultFromTreeItem', [kok 'SZmin(1),Zmax(1)'], '3D:RunID:0');
al  = @(r, ad) reshape(double(invoke(r, 'GetArray', ad)), [], 1);
s.f   = al(r21, 'x');
s.S11 = complex(al(r11, 'yre'), al(r11, 'yim'));
s.S21 = complex(al(r21, 'yre'), al(r21, 'yim'));

% 6) Fizik kontrolü: pasif yapı enerji üretemez
assert(max(abs(s.S11).^2 + abs(s.S21).^2) <= 1.01, 'Enerji toplami 1''i asti!');
end