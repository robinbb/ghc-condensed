{-# LANGUAGE Haskell2010 #-}
module Fixity where


import Data.Eq ((==))
import Control.Monad (fail, (>>=), (>>))
import GHC.Records (getField)
import Prelude (fromInteger, fromRational, negate)

import Prelude

(+++), (***), (///) :: a -> a -> a
(+++) = undefined
(***) = undefined
(///) = undefined


infix 6 +++
infixl 7 ***
infixr 8 ///
