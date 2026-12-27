{-# LANGUAGE PatternSynonyms, ViewPatterns #-}
-- A transparent pattern synonym may provide constraints, and the data
-- constructors of its definition may bind a dictionary or a GADT's
-- equality. SNat, SSymbol and TypeRep carry no COMPLETE pragma: each match
-- below is total, and each do-bind needs no MonadFail, which Identity
-- lacks. A set whose member views through a function the checker cannot
-- evaluate is believed.
module TransparentPatSyn06 where

import Prelude (Bool(..), Int, Integer, String, fromInteger, pure, (>>=), type (~))
import Data.Functor.Identity (Identity)
import GHC.TypeNats (SNat, data SNat, natVal)
import GHC.TypeLits (SSymbol, data SSymbol, symbolVal)
import Type.Reflection (TypeRep, data TypeRep, typeRep)
import Numeric.Natural (Natural)

nat :: SNat n -> Natural
nat s@SNat = natVal s

sym :: SSymbol s -> String
sym s@SSymbol = symbolVal s

rep :: TypeRep a -> TypeRep a
rep TypeRep = typeRep

natM :: Identity (SNat n) -> Identity Natural
natM m = do
  s@SNat <- m
  pure (natVal s)

data Is a where
  IsInt :: Is Int

pattern PInt :: () => (a ~ Int) => Is a
pattern PInt = IsInt

int :: Is a -> a -> Int
int PInt n = n

intM :: Identity (Is a) -> a -> Identity Int
intM m n = do
  PInt <- m
  pure n

data N = Z | S N

pattern IsZ :: N
pattern IsZ = Z

pattern Pos :: N
pattern Pos <- (isPos -> True)

isPos :: N -> Bool
isPos n = case n of
  Z   -> False
  S _ -> True
{-# COMPLETE IsZ, Pos #-}

sign :: N -> Integer
sign IsZ = 0
sign Pos = 1
