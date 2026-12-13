-- !!! Caused a crash in GHC 5.04.2, fixed in CoreToStg.lhs rev. 1.98

module Main (main, T2(..)) where

import Data.Eq ((==))
import Prelude (fromInteger)
import Prelude (error)
import Data.Int (Int)
import System.IO (putStrLn)
data T1 = T1
data T2 = C1 !T1 | C2
data T3 = C3 !T2 Int

{-# NOINLINE f #-}
f 0 = C3 (C1 T1) 42
f n = C3 (C1 T1) n

main = case f 23 of
          C3 y _ -> case y of
                        C1 T1 -> putStrLn "ok"
                        _ -> error "main: unexpected value"
