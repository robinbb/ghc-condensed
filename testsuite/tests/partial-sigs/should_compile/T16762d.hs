{-# LANGUAGE TypeFamilies #-}

module Foo where

import Data.Int (Int)


type family F (a::k) (b::k)

-- Tricky because we can't quantify the '_' variable outside.
-- See Note [Generalising in tcTyFamInstEqnGuts] in TyCl

type instance forall _k (_x::_k). F _x _  = Int
