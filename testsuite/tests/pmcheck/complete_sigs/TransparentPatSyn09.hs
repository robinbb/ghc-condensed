{-# LANGUAGE PatternSynonyms, ViewPatterns #-}
-- The checker decides what TransparentPatSyn08's synonyms cover: a clause
-- after synonyms that bind existentials or view through one function, and
-- cover their type, is redundant, and so is a clause after the members of
-- a believed pragma, whatever the kind of the member matched last.
module TransparentPatSyn09 where

import Prelude (Bool(..), Int, Maybe(..), even, fromInteger, (+), type (~))
import Type.Reflection (TypeRep, data App, data Con)

arity :: TypeRep a -> Int
arity (App f _) = arity f + 1
arity (Con _)   = 0
arity _         = 1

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

pattern Base :: T a
pattern Base <- (view -> IsBase)

depth :: T a -> Int
depth (P b c) = depth b + depth c + 1
depth Base    = 0
depth _       = 1

newtype Parity = Parity Int

isEven :: Parity -> Bool
isEven (Parity n) = even n

pattern Even, Odd :: Parity
pattern Even <- (isEven -> True)
pattern Odd  <- (isEven -> False)

parity :: Parity -> Int
parity Even = 0
parity Odd  = 1
parity _    = 2

pattern Empty :: [a]
pattern Empty <- (isNil -> True)

pattern Cons :: a -> [a] -> [a]
pattern Cons x xs <- (uncons -> Just (x, xs))
{-# COMPLETE Empty, Cons #-}
{-# COMPLETE [], Cons #-}

isNil :: [a] -> Bool
isNil []      = True
isNil (_ : _) = False

uncons :: [a] -> Maybe (a, [a])
uncons []       = Nothing
uncons (x : xs) = Just (x, xs)

len :: [a] -> Int
len Empty       = 0
len (Cons _ xs) = len xs + 1
len _           = 2

len' :: [a] -> Int
len' []          = 0
len' (Cons _ xs) = len' xs + 1
len' _           = 2

len'' :: [a] -> Int
len'' (Cons _ xs) = len'' xs + 1
len'' Empty       = 0
len'' _           = 2
