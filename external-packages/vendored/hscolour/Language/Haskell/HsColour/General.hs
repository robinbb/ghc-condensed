
module Language.Haskell.HsColour.General(
    dropLast, dropFirst
    ) where


import Prelude  -- prelude-imports: no dump; list the names by hand

dropLast :: Eq a => a -> [a] -> [a]
dropLast x [y] | x == y = []
dropLast x (y:ys) = y : dropLast x ys
dropLast _ [] = []


dropFirst :: Eq a => a -> [a] -> [a]
dropFirst x (y:ys) | x == y = ys
dropFirst _ ys = ys
