{-# LANGUAGE PatternSynonyms, ViewPatterns,
 StandaloneDeriving #-}
module ShouldCompile where

import Data.Eq ((==))
import Prelude (error, fromInteger)

import Data.Bool (Bool(False, True))
import Data.Eq (Eq)
import Data.Int (Int)
import Text.Show (Show)

-- Testing that selectors work properly with prov and req thetas

data T a b where
  MkT :: (Show b) => a -> b -> T a b

deriving instance Show (T Int A)

data G a b = MkG { care :: a,  y :: (Show b => b) }

pattern ExNumPat :: (Eq b) => (Show b) => b -> T Int b
pattern ExNumPat{x} = MkT 42 x

data A = A | B deriving (Show, Eq)

-- The updates through ExNumPat's field after a match on the synonym:
-- ExNumPat does not cover MkT 43 _, so the update alone may fail, an
-- error in this compiler. f3's scrutinee is MkT 42 A, which the checker
-- sees ExNumPat match, so its case needs no other alternative.
f3 :: T Int A
f3 = case MkT 42 A of
  t@ExNumPat{} -> t { x = B }

f5 :: T Int A
f5 = case ExNumPat A of
  t@ExNumPat{} -> t { x = B }
  _ -> error "f5: not an ExNumPat"


f4 = (MkG 42 True) { y = False }
