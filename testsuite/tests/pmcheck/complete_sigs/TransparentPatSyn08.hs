{-# LANGUAGE PatternSynonyms, ViewPatterns #-}
-- A transparent pattern synonym may bind existential type variables, and
-- a view through a top-level function is keyed by the function, so its
-- pattern may fail: two synonyms matching different results of one
-- function cover its type together. Every match below but the last two is
-- total with no COMPLETE pragma, and each would be a non-exhaustive match
-- if the checker treated its synonyms as opaque. A pragma over views
-- through different functions is believed.
module TransparentPatSyn08 where

import Prelude (Bool(..), Int, Maybe(..), error, even, fromInteger, (+), type (~))
import Type.Reflection (TypeRep, data App, data Con, data Con')

-- Typeable's App and Con view through splitApp, and App binds the
-- existentials of its IsApp constructor
arity :: TypeRep a -> Int
arity (App f _) = arity f + 1
arity (Con _)   = 0

tyCon :: TypeRep a -> Int
tyCon (App _ _)  = 0
tyCon (Con' _ _) = 1

-- The same shape, with a synonym that declares its existentials and one
-- whose existentials are inferred
data T a where
  TPair :: T b -> T c -> T (b, c)
  TInt  :: T Int

data View a where
  IsPair :: T b -> T c -> View (b, c)
  IsBase :: View a

view :: T a -> View a
view (TPair b c) = IsPair b c
view TInt        = IsBase

pattern P :: () => (a ~ (b, c)) => T b -> T c -> T a
pattern P b c <- (view -> IsPair b c)

pattern Q b c <- (view -> IsPair b c)

pattern Base :: T a
pattern Base <- (view -> IsBase)

depth :: T a -> Int
depth (P b c) = depth b + depth c + 1
depth Base    = 0

depth' :: T a -> Int
depth' (Q b c) = depth' b + depth' c + 1
depth' Base    = 0

-- A synonym whose declared existential the definition fills in, as
-- foldl's Fold1_ does: irrefutable
newtype Box = Box Int

pattern Hide :: () => forall x. (Int -> x) -> x -> Box
pattern Hide f v <- (unbox -> (f, v))

unbox :: Box -> (Int -> Int, Int)
unbox (Box n) = (\m -> m + n, n)

open :: Box -> Bool
open (Hide _ _) = True

-- Two results of one function
newtype Parity = Parity Int

isEven :: Parity -> Bool
isEven (Parity n) = even n

pattern Even, Odd :: Parity
pattern Even <- (isEven -> True)
pattern Odd  <- (isEven -> False)

parity :: Parity -> Int
parity Even = 0
parity Odd  = 1

-- FZ and FS cover Fin with no pragma; the empty case scrutinises the view,
-- whose type FinView 'Z has no constructor
data Nat = Z | S Nat

newtype Fin (n :: Nat) = Fin Int

data FinView n where
  VZ :: FinView ('S n)
  VS :: Fin n -> FinView ('S n)

viewFin :: Fin n -> FinView n
viewFin (Fin _) = error "viewFin"

pattern FZ :: () => (n ~ 'S m) => Fin n
pattern FZ <- (viewFin -> VZ)

pattern FS :: () => (n ~ 'S m) => Fin m -> Fin n
pattern FS m <- (viewFin -> VS m)

finZAbsurd :: Fin 'Z -> a
finZAbsurd x = case viewFin x of {}

-- Views through different functions do not refute each other, so the
-- checker cannot decide this pragma, and believes it
pattern Empty :: [a]
pattern Empty <- (isNil -> True)

pattern Cons :: a -> [a] -> [a]
pattern Cons x xs <- (uncons -> Just (x, xs))
{-# COMPLETE Empty, Cons #-}

isNil :: [a] -> Bool
isNil []      = True
isNil (_ : _) = False

uncons :: [a] -> Maybe (a, [a])
uncons []       = Nothing
uncons (x : xs) = Just (x, xs)

len :: [a] -> Int
len Empty       = 0
len (Cons _ xs) = len xs + 1
