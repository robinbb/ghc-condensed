module Fib (foo) where

import Data.Int (Int)
import Prelude (
                Num(fromInteger),
                undefined)

foo :: Int
foo = 23

-- | Calculate Fibonacci number of given 'Num'.
--
-- >>> putStrLn "foo"
-- foo
-- >>> putStr "bar"
-- bar
--
-- >>> putStrLn "baz"
-- baz
_fib :: (Num t, Num t1) => t -> t1
_fib _ = undefined
