-- !!! ds019 -- mixed var and uni-constructor pats

module ShouldCompile where

f (_,_,_) _     _ = []
f _d       (_j,_k) _p = []
f (_e,_f,_g) _l     _q = []
f _h       (_m,_n) _r = []
