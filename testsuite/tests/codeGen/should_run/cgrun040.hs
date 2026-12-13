module Main(main, Burble(..)) where

import Prelude (fromInteger)
import Prelude (error)

import Data.Int (Int)
import System.IO (print)
import Prelude (Num((+)))

data Burble a = B1 { op1 :: a -> Int, op2 :: Int -> a, op3 :: Int}
              | B2 { op2 :: Int -> a, op4 :: Int -> Int }


f1 :: Int -> Burble Int
f1 n = B1 { op1 = \x->x+n, op2 = \x -> x, op3 = n }

f2 :: Burble a -> Int -> Int
f2 r@(B1 {op1 = op1 , op2 = op2 }) n = op1 (op2 n) + op3 r
f2 _ _ = error "f2: unexpected arguments"

f3 :: Burble a -> Burble a
f3 x@(B1 {op3=op3}) = x {op3 = op3+1}
f3 _ = error "f3: unexpected argument"

main = print (f2 (f3 (f1 3)) 4)
