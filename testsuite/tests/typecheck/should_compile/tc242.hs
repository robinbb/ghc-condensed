module Bug where

import Data.List ((++))
import Data.Int (Int)
import Prelude (error, seq)

f1 :: forall a. [a] -> [a]
f1 (x:xs) = xs ++ [ x :: a ]   -- OK
f1 _ = error "f1: unexpected argument"

f2 :: forall a. [a] -> [a]
f2 = \case (x:xs) -> xs ++ [ x :: a ]
           _ -> error "f2: unexpected value"   -- OK

-- This pair is a cut-down version of #2030
isSafe alts = isSafeAlts alts

isSafeAlts :: forall m . Int -> m Int
isSafeAlts x = error "urk"
  where
    _isSafeAlt :: Int -> m Int
    _isSafeAlt alt = isSafe `seq` error "urk"

