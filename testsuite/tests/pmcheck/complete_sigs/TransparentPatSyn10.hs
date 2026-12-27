{-# LANGUAGE PatternSynonyms, ViewPatterns #-}
-- A COMPLETE pragma whose members all view through one function is false
-- when they miss one of its results: a match on Small alone would fail at
-- runtime. The sets of the second half relate two functions, or a function
-- and a constructor, and are believed.
module TransparentPatSyn10 where

import Prelude (Bool(..), Int, Maybe(..), Ordering(..), compare, fromInteger, (<))

isSmall :: Int -> Bool
isSmall n = n < 10

pattern Small :: Int
pattern Small <- (isSmall -> True)
{-# COMPLETE Small #-}

-- Two of three results
order :: Int -> Ordering
order n = compare n 10

pattern Less, Same :: Int
pattern Less <- (order -> LT)
pattern Same <- (order -> EQ)
{-# COMPLETE Less, Same #-}

-- Below the constructor of a newtype, at two depths of the result
newtype Box a = Box [a]

uncons :: [a] -> Maybe (a, [a])
uncons []       = Nothing
uncons (x : xs) = Just (x, xs)

pattern Full :: a -> Box a
pattern Full x <- Box (uncons -> Just (x, _))
{-# COMPLETE Full #-}

-- Believed: the checker cannot relate isNil to uncons
isNil :: [a] -> Bool
isNil []      = True
isNil (_ : _) = False

pattern None :: Box a
pattern None <- Box (isNil -> True)
{-# COMPLETE None, Full #-}

-- Believed: nor isNil to the constructor
pattern Some :: [a]
pattern Some <- (isNil -> False)
{-# COMPLETE [], Some #-}

-- Believed: the same function of two parts of the value
data Two = Two Int Int

pattern FirstSmall, SecondLarge :: Two
pattern FirstSmall  <- Two (isSmall -> True) _
pattern SecondLarge <- Two _ (isSmall -> False)
{-# COMPLETE FirstSmall, SecondLarge #-}
