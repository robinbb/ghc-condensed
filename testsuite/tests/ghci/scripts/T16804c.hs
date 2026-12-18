module T16804c where

import Data.Bool (Bool)

import T16804a

t :: Test
t = A

localScope :: Test -> Bool
localScope arg = testFunction t arg

localScope2 :: Test -> Bool
localScope2 a = testFunction B a

localScope3 :: Test -> Bool
localScope3 a = testFunction a A
