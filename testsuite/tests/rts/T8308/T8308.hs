{-# LANGUAGE BangPatterns #-}
import Prelude (fromInteger)
import Data.Int (Int)
import System.IO (print)
import Prelude (Num((+)))
data Test = Test !Int

{-# NOINLINE f #-}
f a = Test (a + 1)

main = let (Test x) = f 1 in print x
