{-# LANGUAGE PatternSynonyms #-}
-- The checker sees through a synonym of an integral or character literal:
-- a literal pattern after the synonym of the same literal is redundant, at
-- each representation the checker gives a literal (Int, Integer, a type
-- with a Num instance, Double, Char, a negated literal), and a COMPLETE
-- pragma over such synonyms is decided. Synonyms of different literals
-- stay distinct, so `distinct` has no error.
module TransparentPatSyn07 where

import Prelude (Char, Double, Int, Integer, fromInteger, negate, (==))
import Data.Word (Word8)

pattern Zero, One :: Int
pattern Zero = 0
pattern One  = 1

pattern Ten, Eleven :: Int
pattern Ten    = 10
pattern Eleven = 11
{-# COMPLETE Ten, Eleven #-}

pattern MinusOne :: Int
pattern MinusOne = -1

pattern Big :: Integer
pattern Big = 100000000000000000000

pattern Seven :: Word8
pattern Seven = 7

pattern Three :: Double
pattern Three = 3

pattern A :: Char
pattern A = 'a'

distinct :: Int -> Int
distinct Zero     = 0
distinct One      = 1
distinct MinusOne = 2
distinct _        = 3

int :: Int -> Int
int Zero = 0
int 0    = 1
int _    = 2

neg :: Int -> Int
neg MinusOne = 0
neg (-1)     = 1
neg _        = 2

integer :: Integer -> Int
integer Big                   = 0
integer 100000000000000000000 = 1
integer _                     = 2

word :: Word8 -> Int
word Seven = 0
word 7     = 1
word _     = 2

double :: Double -> Int
double Three = 0
double 3     = 1
double _     = 2

char :: Char -> Int
char A   = 0
char 'a' = 1
char _   = 2
