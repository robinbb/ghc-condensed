module Main (main) where

import Prelude  -- prelude-imports: no dump; list the names by hand

-- See #149

-- Currently (with GHC 7.0) the CSE works, just,
-- but it's delicate.


main :: IO ()
main = print $ playerMostOccur1 [1..m]

m :: Int
m = 22

playerMostOccur1 :: [Int] -> Int
playerMostOccur1 [a] = a
playerMostOccur1 (x:xs)
 | numOccur x (x:xs) > numOccur (playerMostOccur1 xs) xs = x
 | otherwise = playerMostOccur1 xs
playerMostOccur1 _ = error "playerMostOccur1: unexpected argument"

numOccur :: Int -> [Int] -> Int
numOccur i is = length is

