{-# LANGUAGE ExistentialQuantification, PatternSynonyms, TypeAbstractions #-}
module T27440d where

import Data.Eq ((==))
import Control.Monad (fail, (>>=), (>>))
import Prelude (fromInteger, fromRational, negate)

import Text.Show (Show)

data S = forall a. Show a => MkS a

pattern P :: Show a => a -> S
pattern P x = MkS @_a x
