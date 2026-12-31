-- !!! multiple definitions, but hidden in patterns
module Foo where

import Prelude

f x = x
  where
    a           = []
    (b,c,a)     = ([],[],d)
    [d,b,_]     = ([],a,[])
