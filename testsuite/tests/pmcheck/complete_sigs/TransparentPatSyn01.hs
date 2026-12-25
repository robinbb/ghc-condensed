{-# LANGUAGE PatternSynonyms, ViewPatterns, UnboxedSums, UnboxedTuples #-}
-- A match on transparent pattern synonyms needs no COMPLETE pragma: the
-- checker sees through their definitions. Every function here is total,
-- and each would be a non-exhaustive match if the checker treated its
-- synonyms as opaque.
module TransparentPatSyn01 where

import Prelude (Int, Bool(..), Maybe(..), Either(..), (+), fromInteger)
import Data.List.NonEmpty (NonEmpty(..))

data Choice a = Choice Bool a

pattern LeftChoice, RightChoice :: a -> Choice a
pattern LeftChoice a = Choice False a
pattern RightChoice a = Choice True a

choice :: Choice Int -> Int
choice (LeftChoice n) = n
choice (RightChoice n) = n + 1

-- Nested definitions, and a synonym defined by another
pattern L :: a -> Maybe (Either a b)
pattern L x = Just (Left x)

pattern R :: b -> Maybe (Either a b)
pattern R y = Just (Right y)

pattern RR :: b -> Maybe (Either a b)
pattern RR y = R y

pattern N :: Maybe (Either a b)
pattern N = Nothing

nested :: Maybe (Either Int Int) -> Int
nested (L x) = x
nested (RR y) = y
nested N = 0

-- Synonyms beside data constructors of the same type
mixed :: Maybe (Either Int Int) -> Int
mixed (L x) = x
mixed (Just (Right y)) = y
mixed Nothing = 0

-- A record synonym over a tuple
pattern Pair :: a -> b -> (a, b)
pattern Pair {pfst, psnd} = (pfst, psnd)

pairSum :: (Int, Int) -> Int
pairSum Pair { pfst = a, psnd = b } = a + b

-- Lists, one synonym infix
pattern Nil :: [a]
pattern Nil = []

pattern Cons :: a -> [a] -> [a]
pattern Cons x xs = x : xs

len :: [a] -> Int
len Nil = 0
len (Cons _ xs) = 1 + len xs

-- An unboxed sum
pattern NoneUB :: (# (# #) | a #)
pattern NoneUB = (# (# #) | #)

pattern SomeUB :: a -> (# (# #) | a #)
pattern SomeUB x = (# | x #)

fromUB :: (# (# #) | Int #) -> Int
fromUB NoneUB = 0
fromUB (SomeUB x) = x

-- A bang pattern in a definition
pattern StrictJust :: a -> Maybe a
pattern StrictJust x <- Just !x

strictly :: Maybe Int -> Int
strictly (StrictJust x) = x
strictly Nothing = 0

-- A COMPLETE set with a transparent and an opaque member: the first clause
-- rules out the definition of Empty, the second matches (:<)
newtype Box = Box [Int]

pattern Empty :: Box
pattern Empty = Box []

pattern (:<) :: Int -> Box -> Box
pattern x :< b <- (uncons' -> Just (x, b))

uncons' :: Box -> Maybe (Int, Box)
uncons' (Box (x : xs)) = Just (x, Box xs)
uncons' (Box []) = Nothing

{-# COMPLETE Empty, (:<) #-}

total :: Box -> Int
total Empty = 0
total (x :< b) = x + total b

-- The same set with the opaque member first: the second clause refutes the
-- definition of Empty only through the field of Box
total' :: Box -> Int
total' (x :< b) = x + total' b
total' Empty = 0

-- A view pattern that cannot fail
swap' :: (a, b) -> (b, a)
swap' (a, b) = (b, a)

pattern Swapped :: b -> a -> (a, b)
pattern Swapped y x <- (swap' -> (y, x))

second :: (Int, Int) -> Int
second (Swapped y _) = y

-- Several occurrences of one view on one value: their argument patterns
-- constrain the same result, so these clauses cover every Cyc
data Comp v = Acyc v | Cyc (NonEmpty v)

toList' :: NonEmpty v -> [v]
toList' (x :| xs) = x : xs

pattern Cyclic :: [v] -> Comp v
pattern Cyclic xs <- Cyc (toList' -> xs)

comp :: Comp Int -> Int
comp (Acyc v) = v
comp (Cyclic []) = 0
comp (Cyclic [x]) = x
comp (Cyclic (x : _)) = x + 1
