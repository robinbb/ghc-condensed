{-# LANGUAGE Haskell2010 #-}
{-# OPTIONS_GHC -fno-warn-redundant-constraints #-}
{-# LANGUAGE TypeFamilies, TypeOperators, EmptyDataDecls #-}

module InstEqContext2  where 


import Data.Eq (Eq((==)))
import Data.Int (Int)
import Prelude (undefined, type (~))

import Data.Kind (Type)
data E (v :: Type) a = E a
data RValue

instance (Eq a, v ~ RValue) => Eq (E v a) where
    E x == E y  =  x == y

a :: E v Int
a = undefined

foo = a == a

