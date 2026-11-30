{-# LANGUAGE Haskell2010 #-}
module NamedWildcardsNotEnabled where

import Data.Eq ((==))
import Control.Monad (fail, (>>=), (>>))
import Prelude (fromInteger, fromRational, negate)

import Data.Bool (not)

foo :: _a -> _b
foo x = not x

-- with the NamedWildcards extension enabled this would lead to the
-- type Bool -> Bool.
