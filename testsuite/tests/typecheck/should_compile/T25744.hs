{-# LANGUAGE QuantifiedConstraints #-}

module T25744 where

import Data.Bool (Bool(False))
import Data.Eq (Eq)
import Data.Int (Int)
import Prelude (error)

foo :: ( forall x. Eq x => Eq ( f x ) ) => f Int -> Bool
foo _ = False

bar :: forall g. ( forall y. Eq y => Eq ( g y ) ) => g Int -> Bool
bar = withUnrelated foo

withUnrelated :: ( Eq ( f v ) => r ) -> r
withUnrelated f = error "not important"
