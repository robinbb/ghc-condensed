{-# LANGUAGE LinearTypes #-}

module LinearLet where

import Prelude (fromInteger)
import Prelude (error)

import Data.Maybe (Maybe(Just, Nothing))
import Data.Bool (Bool(False, True))
import Data.Int (Int)

-- Tests behaviour of linear lets that are generalised: a local binding is
-- generalised only when its free variables are closed, as the where-bound `f`
-- of `g` below is.

-- Because the multiplicity annotation on the let, `y` is given a monomorphic
-- type. Otherwise it would run afoul of Note [Non-variable pattern bindings aren't linear] in GHC.Tc.Gen.Bind
f :: Maybe a %1 -> a
f x = let %1 !y = case x of { Just y' -> y'; Nothing -> error "f: unexpected value" } in y

-- Variable pattern bindings can be generalised.
g :: Bool -> Int
g b =
  case b of
  True -> f' 0
  False -> f' (\x -> x) 1
  where
    %1 f' = (\x -> x)
