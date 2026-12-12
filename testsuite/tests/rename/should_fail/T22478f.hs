{-# LANGUAGE TypeAbstractions #-}
{-# OPTIONS_GHC -Werror=unticked-promoted-constructors #-}
module T where

data Proxy a = P
data Op a b = a :- b

f (P @[_a,_])    = ()
g (P @(_a :- _)) = ()
