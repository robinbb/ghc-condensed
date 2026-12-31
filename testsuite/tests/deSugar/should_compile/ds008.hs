-- !!! ds008 -- free tyvars on RHSs
--
-- these tests involve way-cool TyApps

module ShouldCompile where

import Prelude

f _ = []

g _ = (f [],[],[],[])

h _ = g (1::Int)
