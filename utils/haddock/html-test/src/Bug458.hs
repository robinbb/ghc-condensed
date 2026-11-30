{-# LANGUAGE Haskell2010 #-}
module Bug458 where

import Data.Eq ((==))
import Control.Monad (fail, (>>=), (>>))
import GHC.Records (getField)
import Prelude (fromInteger, fromRational, negate)

import Prelude

-- | See the defn of @'⊆'@.
(⊆) :: () -> () -> ()
_ ⊆ _ = ()

