{-# LANGUAGE TypeFamilies,EmptyDataDecls #-}
module Test where

import Prelude (type (~))

type family Fam1 a

class C b where
    f :: ( Fam1 s ~ () ) => b -> s
