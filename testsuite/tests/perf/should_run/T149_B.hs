module Main (main) where

import Prelude  -- prelude-imports: no dump; list the names by hand

-- See #149

-- Currently (with GHC 7.0) the CSE works, just,
-- but it's delicate.


main :: IO ()
main = print $ playerMostOccur2 [1..m]

m :: Int
m = 22

playerMostOccur2 :: [Int] -> Int
playerMostOccur2 [a] = a
playerMostOccur2 (x:xs)
 | numOccur x (x:xs) > numOccur pmo xs = x
 | otherwise = pmo
    where pmo = playerMostOccur2 xs
playerMostOccur2 _ = error "playerMostOccur2: unexpected argument"

numOccur :: Int -> [Int] -> Int
numOccur i is = length is

