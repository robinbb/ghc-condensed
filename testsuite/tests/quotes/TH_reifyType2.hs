-- test reification of polymorphic types

module TH_reifyType1
where

import Data.List (length)

import Language.Haskell.TH

type_length :: InfoQ
type_length = reify 'length
