{-# LANGUAGE GADTs      #-}
module T15323 where

import Data.Eq (Eq)

data MaybeDefault v where
    TestParens  :: forall v . (Eq v) => MaybeDefault v
