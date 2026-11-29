{-# LANGUAGE PatternSynonyms #-}
{-# LANGUAGE TypeOperators #-}
module T18052a where

import Data.List ((++))
import Data.Either (Either)

(+++) = (++)
pattern x :||: y = (x,y)
type (^^^) = Either
data (&&&)
