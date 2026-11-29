module OverloadedRecFldsFail12_A where

import Data.Int (Int)

{-# WARNING foo "Deprecated foo" #-}
{-# WARNING bar "Deprecated bar" #-}
data T = MkT { foo :: Int, bar :: Int }
