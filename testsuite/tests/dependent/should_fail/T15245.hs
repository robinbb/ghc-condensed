{-# LANGUAGE TypeFamilies, TypeApplications #-}

module T15245 where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Type.Reflection

data family K
data instance K = MkK

main = print (typeRep @'MkK)
