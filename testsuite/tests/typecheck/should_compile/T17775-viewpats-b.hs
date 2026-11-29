{-# LANGUAGE ViewPatterns #-}

module ViewPats where

import Data.Bool (Bool)
import Data.Eq (Eq((==)))
import Data.Int (Int)

ex2 :: forall a. a -> a -> Int -> Eq a => Bool
-- Reject: only skolemise over two args
ex2 x ((== x) -> result) = \ _ -> result
