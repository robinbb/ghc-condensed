{-# LANGUAGE ViewPatterns #-}

module ViewPats where

import Prelude

ex2 :: forall a. a -> a -> Int -> Eq a => Bool
-- Reject: only skolemise over two args
ex2 x ((== x) -> result) = \ _ -> result
